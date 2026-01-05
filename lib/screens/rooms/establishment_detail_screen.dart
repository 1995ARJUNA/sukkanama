import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sukkanama/core/models/establishment.dart'; // Import Establishment model
import 'package:sukkanama/core/services/establishment_service.dart'; // Import EstablishmentService
import 'package:sukkanama/core/models/room_model.dart'; // Import Room model
import 'package:sukkanama/core/services/room_service.dart'; // Import RoomService

import 'package:sukkanama/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:sukkanama/screens/rooms/search_results_screen.dart'; // For SearchType enum
import 'package:sukkanama/screens/rooms/room_details_screen.dart'; // Import RoomDetailsScreen
import 'package:sukkanama/core/models/booking_model.dart'; // Import BookingModel

class EstablishmentDetailScreen extends StatefulWidget {
  static const String routeName = '/establishment_detail';

  final SearchType? searchType;
  final String establishmentId;
  final DateTime selectedDate;
  final int? numberOfDays;
  final DateTime? checkoutDate;
  final int? elderCount;
  final int? childCount;
  final List<int>? childrenAges;
  final String? district;
  final String? nearestCity;

  const EstablishmentDetailScreen({
    super.key,
    this.searchType,
    required this.establishmentId,
    required this.selectedDate,
    this.numberOfDays,
    this.checkoutDate,
    this.elderCount,
    this.childCount,
    this.childrenAges,
    this.district,
    this.nearestCity,
  });

  @override
  State<EstablishmentDetailScreen> createState() =>
      _EstablishmentDetailScreenState();
}

class _EstablishmentDetailScreenState extends State<EstablishmentDetailScreen>
    with TickerProviderStateMixin {
  final EstablishmentService _establishmentService = EstablishmentService();
  final RoomService _roomService = RoomService();

  Establishment? _establishment;
  bool _isLoadingEstablishment = true;
  Set<String> _selectedRoomIds = {};
  Map<String, Room> _availableRooms = {};
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _fetchEstablishmentDetails();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchEstablishmentDetails() async {
    try {
      final establishment = await _establishmentService.getEstablishmentById(
        widget.establishmentId,
      );
      if (mounted) {
        setState(() {
          _establishment = establishment;
          _isLoadingEstablishment = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching establishment details: $e');
      if (mounted) {
        setState(() {
          _isLoadingEstablishment = false;
        });
      }
    }
  }

  Future<bool> _isRoomAvailable(String roomId) async {
    try {
      final numberOfDays = widget.numberOfDays ?? 1;
      final List<Future<QuerySnapshot>> availabilityChecks = [];

      for (int i = 0; i < numberOfDays; i++) {
        final checkDate = DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
        ).add(Duration(days: i));

        // Check for bookings on this date
        final bookingQuery = FirebaseFirestore.instance
            .collection('bookings')
            .where('roomId', isEqualTo: roomId)
            .where('startDate', isLessThanOrEqualTo: checkDate)
            .where('endDate', isGreaterThanOrEqualTo: checkDate)
            .where(
              'bookingStatus',
              whereIn: [
                'pending',
                'temporaryConfirm',
                'confirmed',
                'checkedIn',
              ],
            );

        availabilityChecks.add(bookingQuery.get());
      }

      final results = await Future.wait(availabilityChecks);

      // If any day has bookings, room is not available
      for (final result in results) {
        if (result.docs.isNotEmpty) {
          return false;
        }
      }

      return true;
    } catch (e) {
      debugPrint('Error checking room availability: $e');
      return false;
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not launch $url')));
      }
    }
  }

  Future<void> _launchCaller(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch dialer for $phoneNumber')),
        );
      }
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final Uri whatsappAppUri = Uri.parse('whatsapp://send?phone=$phoneNumber');
    final Uri whatsappWebUri = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(whatsappAppUri)) {
      await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(whatsappWebUri)) {
      await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch WhatsApp for $phoneNumber')),
        );
      }
    }
  }

  Future<void> _launchMap(String? googleLocationAddress) async {
    if (googleLocationAddress == null || googleLocationAddress.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location data is not available.')),
        );
      }
      return;
    }
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(googleLocationAddress)}';
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(
        Uri.parse(googleMapsUrl),
        mode: LaunchMode.externalApplication,
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the map.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingEstablishment) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading Details...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_establishment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Establishment not found.')),
      );
    }

    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(_establishment!.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Rooms'),
            Tab(text: 'Details'),
            Tab(text: 'Reviews'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _establishment!.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: 4.5, // Placeholder
                      itemBuilder: (context, index) =>
                          const Icon(Icons.star, color: Colors.amber),
                      itemCount: 5,
                      itemSize: 20.0,
                    ),
                    const SizedBox(width: 5),
                    Text('(4.5, 12 reviews)'), // Placeholder
                  ],
                ),
                const SizedBox(height: 10),
                Text('Address: ${_establishment!.address}'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.call, color: Colors.blue),
                      onPressed: () => _launchCaller(_establishment!.voiceNo),
                      tooltip: 'Call',
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat, color: Colors.green),
                      onPressed: () =>
                          _launchWhatsApp(_establishment!.whatsappNo),
                      tooltip: 'WhatsApp',
                    ),
                    IconButton(
                      icon: const Icon(Icons.location_on, color: Colors.red),
                      onPressed: () =>
                          _launchMap(_establishment!.googleLocationAddress),
                      tooltip: 'Open Map',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(thickness: 1, height: 20),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRoomsTab(currentUser?.uid),
                _buildDetailsTab(),
                _buildReviewsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsTab(String? currentUserId) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Rooms:',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<Room>>(
            stream: _roomService.getRoomsForEstablishment(_establishment!.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No rooms available.'));
              }
              final rooms = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rooms.length,
                itemBuilder: (context, index) => _buildRoomCard(rooms[index]),
              );
            },
          ),
          if (_selectedRoomIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    _showBookingConfirmationDialog();
                  },
                  child: const Text('Book Now'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showBookingConfirmationDialog() {
    final selectedRooms = _selectedRoomIds
        .map((id) => _availableRooms[id])
        .whereType<Room>()
        .toList();
    final totalPrice = selectedRooms.fold<double>(
      0,
      (sum, room) => sum + room.price,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Booking'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Selected Rooms: ${selectedRooms.length}'),
              const SizedBox(height: 8),
              ...selectedRooms.map((room) => Text('• ${room.name}')),
              const SizedBox(height: 12),
              Text(
                'Total Price: LKR ${totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Continue'),
              onPressed: () {
                Navigator.of(context).pop();

                // Navigate to booking confirmation for the first selected room
                if (selectedRooms.isNotEmpty) {
                  final room = selectedRooms.first;
                  Navigator.pushNamed(
                    context,
                    '/booking_confirmation',
                    arguments: {
                      'establishmentId': widget.establishmentId,
                      'roomId': room.id,
                      'roomType': 'Standard', // Default room type
                      'startDate': widget.selectedDate,
                      'endDate': widget.selectedDate.add(
                        Duration(days: widget.numberOfDays ?? 1),
                      ),
                      'totalAmount': totalPrice,
                      'numberOfDays': widget.numberOfDays ?? 1,
                      'establishmentName': _establishment!.name,
                      'roomName': room.name,
                      'selectedTime': null, // For day bookings
                    },
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Booking & Financials Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking & Financials',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailItem(
                    Icons.book_online,
                    'Booking Type',
                    _establishment!.bookingType,
                  ),
                  if (_establishment!.bookingType == 'day') ...[
                    _buildDetailItem(
                      Icons.access_time,
                      'Check-in Time',
                      _establishment!.dayBookingCheckinTime ?? 'Not set',
                    ),
                    _buildDetailItem(
                      Icons.access_time_filled,
                      'Check-out Time',
                      _establishment!.dayBookingCheckoutTime ?? 'Not set',
                    ),
                  ] else ...[
                    _buildDetailItem(
                      Icons.access_time,
                      'Start Time',
                      _establishment!.hourlyBookingStartTime ?? 'Not set',
                    ),
                    _buildDetailItem(
                      Icons.access_time_filled,
                      'End Time',
                      _establishment!.hourlyBookingEndTime ?? 'Not set',
                    ),
                  ],
                  _buildDetailItem(
                    Icons.meeting_room,
                    'Book Rooms Separately',
                    _establishment!.canBookRoomsSeparately ? 'Yes' : 'No',
                  ),
                  _buildDetailItem(
                    Icons.fastfood,
                    'Food & Beverages',
                    _establishment!.foodAndBeveragesAvailable ? 'Yes' : 'No',
                  ),
                  if (_establishment!.menuCardUrl != null)
                    ListTile(
                      leading: const Icon(Icons.menu_book),
                      title: const Text('Menu Card'),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => _launchUrl(_establishment!.menuCardUrl!),
                    ),
                  _buildDetailItem(
                    Icons.attach_money,
                    'Extra Head Fee',
                    'LKR ${_establishment!.extraHeadFee.toStringAsFixed(2)}',
                  ),
                  _buildDetailItem(
                    Icons.payment,
                    'Booking Advance',
                    '${_establishment!.bookingAdvancePercentage}%',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Cancellation Policy Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cancellation Policy',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailItem(
                    Icons.policy,
                    'Cancellation Policy',
                    '${_establishment!.cancellationPolicyDays} days before check-in',
                  ),
                  _buildDetailItem(
                    Icons.receipt,
                    'Refund Percentage',
                    '${_establishment!.cancellationRefundPercentage}%',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Contact Information Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact Information',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  _buildDetailItem(
                    Icons.phone,
                    'Voice Number',
                    _establishment!.voiceNo,
                  ),
                  _buildDetailItem(
                    Icons.chat,
                    'WhatsApp Number',
                    _establishment!.whatsappNo,
                  ),
                  _buildDetailItem(
                    Icons.call,
                    'Landline No',
                    _establishment!.landlineNo,
                  ),
                  if (_establishment!.email != null)
                    _buildDetailItem(
                      Icons.email,
                      'Email',
                      _establishment!.email!,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Other Details
          _buildDetailItem(
            Icons.rule,
            'Booking Rules',
            _establishment!.bookingRulesText ?? 'Not specified',
          ),
          _buildDetailItem(
            Icons.widgets,
            'Extra Facilities',
            _establishment!.extraFacilities ?? 'None',
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Customer Reviews'),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('establishments')
                .doc(widget.establishmentId)
                .collection('reviews')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No reviews yet.'));
              }
              final reviews = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                itemBuilder: (context, index) {
                  final reviewData =
                      reviews[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                reviewData['userName'] ?? 'Anonymous',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                reviewData['createdAt'] != null
                                    ? DateFormat('MMM d, yyyy').format(
                                        (reviewData['createdAt'] as Timestamp)
                                            .toDate(),
                                      )
                                    : '',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          RatingBarIndicator(
                            rating:
                                (reviewData['rating'] as num?)?.toDouble() ??
                                0.0,
                            itemBuilder: (context, index) =>
                                const Icon(Icons.star, color: Colors.amber),
                            itemCount: 5,
                            itemSize: 15.0,
                          ),
                          const SizedBox(height: 8),
                          Text(reviewData['comment'] ?? ''),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                '/add_review',
                arguments: {
                  'establishmentId': widget.establishmentId,
                  'establishmentName': _establishment!.name,
                },
              ),
              child: const Text('Add Review'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(Room room) {
    return FutureBuilder<bool>(
      future: _isRoomAvailable(room.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final isAvailable = snapshot.data ?? false;
        final isSelected = _selectedRoomIds.contains(room.id);

        if (!isAvailable) {
          return Opacity(
            opacity: 0.5,
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (room.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: Image.network(
                          room.imageUrl,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => Container(
                            height: 120,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 40),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      room.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildDetailIcon(Icons.person, '${room.elders} Elders'),
                        const SizedBox(width: 8),
                        _buildDetailIcon(
                          Icons.child_care,
                          '${room.children} Children',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildDetailIcon(
                          Icons.king_bed,
                          '${room.singleBeds} Single',
                        ),
                        const SizedBox(width: 8),
                        _buildDetailIcon(
                          Icons.king_bed,
                          '${room.doubleBeds} Double',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Compact facilities display
                    Wrap(
                      spacing: 4.0,
                      runSpacing: 2.0,
                      children: room.facilities
                          .where(
                            (f) => [
                              'wifi',
                              'ac',
                              'private pool',
                            ].contains(f.toLowerCase()),
                          )
                          .take(3) // Limit to 3 facilities for compact view
                          .map(
                            (facility) => Chip(
                              padding: EdgeInsets.zero,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              label: Text(
                                facility,
                                style: const TextStyle(fontSize: 10),
                              ),
                              avatar: _getFacilityIcon(facility),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'LKR ${room.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.red[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Not Available',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              RoomDetailsScreen.routeName,
              arguments: room,
            );
          },
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: isSelected ? 8 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (room.imageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.network(
                        room.imageUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 40),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    room.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildDetailIcon(Icons.person, '${room.elders} Elders'),
                      const SizedBox(width: 8),
                      _buildDetailIcon(
                        Icons.child_care,
                        '${room.children} Children',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildDetailIcon(
                        Icons.king_bed,
                        '${room.singleBeds} Single',
                      ),
                      const SizedBox(width: 8),
                      _buildDetailIcon(
                        Icons.king_bed,
                        '${room.doubleBeds} Double',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Compact facilities display
                  Wrap(
                    spacing: 4.0,
                    runSpacing: 2.0,
                    children: room.facilities
                        .where(
                          (f) => [
                            'wifi',
                            'ac',
                            'private pool',
                          ].contains(f.toLowerCase()),
                        )
                        .take(3) // Limit to 3 facilities for compact view
                        .map(
                          (facility) => Chip(
                            padding: EdgeInsets.zero,
                            labelPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            label: Text(
                              facility,
                              style: const TextStyle(fontSize: 10),
                            ),
                            avatar: _getFacilityIcon(facility),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'LKR ${room.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            if (_selectedRoomIds.contains(room.id)) {
                              _selectedRoomIds.remove(room.id);
                            } else {
                              _selectedRoomIds.add(room.id);
                              _availableRooms[room.id] = room;
                            }
                          });
                        },
                        child: Text(isSelected ? 'Deselect' : 'Select'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailIcon(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[800])),
      ],
    );
  }

  Icon _getFacilityIcon(String facility) {
    switch (facility.toLowerCase()) {
      case 'ac':
        return const Icon(Icons.ac_unit);
      case 'tv':
        return const Icon(Icons.tv);
      case 'wifi':
        return const Icon(Icons.wifi);
      case 'hot water':
        return const Icon(Icons.hot_tub);
      case 'private pool':
        return const Icon(Icons.pool);
      default:
        return const Icon(Icons.room_service);
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }

  Widget _buildDetailItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
