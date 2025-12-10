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

class EstablishmentDetailScreen extends StatefulWidget {
  static const String routeName = '/establishment_detail';

  final SearchType? searchType;
  final String establishmentId;
  final DateTime selectedDate;
  final int? numberOfDays;

  const EstablishmentDetailScreen({
    super.key,
    this.searchType,
    required this.establishmentId,
    required this.selectedDate,
    this.numberOfDays,
  });

  @override
  State<EstablishmentDetailScreen> createState() => _EstablishmentDetailScreenState();
}

class _EstablishmentDetailScreenState extends State<EstablishmentDetailScreen> with TickerProviderStateMixin {
  final EstablishmentService _establishmentService = EstablishmentService();
  final RoomService _roomService = RoomService();

  Establishment? _establishment;
  bool _isLoadingEstablishment = true;
  String? _selectedRoomId;
  Room? _selectedRoom;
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
      final establishment = await _establishmentService.getEstablishmentById(widget.establishmentId);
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

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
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
    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(googleLocationAddress)}';
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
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
                Text(_establishment!.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 5),
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: 4.5, // Placeholder
                      itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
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
                      onPressed: () => _launchWhatsApp(_establishment!.whatsappNo),
                      tooltip: 'WhatsApp',
                    ),
                    IconButton(
                      icon: const Icon(Icons.location_on, color: Colors.red),
                      onPressed: () => _launchMap(_establishment!.googleLocationAddress),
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
          Text('Available Rooms:', style: Theme.of(context).textTheme.titleLarge),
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
          if (_selectedRoomId != null)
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
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Booking'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Room: ${_selectedRoom?.name}'),
              Text('Price: LKR ${_selectedRoom?.price.toStringAsFixed(2)}'),
              // Add more booking details here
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
              child: const Text('Place Booking'),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed('/my_bookings');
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
                  _buildDetailItem(Icons.book_online, 'Booking Type', _establishment!.bookingType),
                  if (_establishment!.bookingType == 'day') ...[
                    _buildDetailItem(Icons.access_time, 'Check-in Time', _establishment!.dayBookingCheckinTime ?? 'Not set'),
                    _buildDetailItem(Icons.access_time_filled, 'Check-out Time', _establishment!.dayBookingCheckoutTime ?? 'Not set'),
                  ] else ...[
                    _buildDetailItem(Icons.access_time, 'Start Time', _establishment!.hourlyBookingStartTime ?? 'Not set'),
                    _buildDetailItem(Icons.access_time_filled, 'End Time', _establishment!.hourlyBookingEndTime ?? 'Not set'),
                  ],
                  _buildDetailItem(Icons.meeting_room, 'Book Rooms Separately', _establishment!.canBookRoomsSeparately ? 'Yes' : 'No'),
                  _buildDetailItem(Icons.fastfood, 'Food & Beverages', _establishment!.foodAndBeveragesAvailable ? 'Yes' : 'No'),
                  if (_establishment!.menuCardUrl != null)
                    ListTile(
                      leading: const Icon(Icons.menu_book),
                      title: const Text('Menu Card'),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => _launchUrl(_establishment!.menuCardUrl!),
                    ),
                  _buildDetailItem(Icons.attach_money, 'Extra Head Fee', 'LKR ${_establishment!.extraHeadFee.toStringAsFixed(2)}'),
                  _buildDetailItem(Icons.payment, 'Booking Advance', '${_establishment!.bookingAdvancePercentage}%'),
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
                  _buildDetailItem(Icons.policy, 'Cancellation Policy', '${_establishment!.cancellationPolicyDays} days before check-in'),
                  _buildDetailItem(Icons.receipt, 'Refund Percentage', '${_establishment!.cancellationRefundPercentage}%'),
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
                  _buildDetailItem(Icons.phone, 'Voice Number', _establishment!.voiceNo),
                  _buildDetailItem(Icons.chat, 'WhatsApp Number', _establishment!.whatsappNo),
                  _buildDetailItem(Icons.call, 'Landline No', _establishment!.landlineNo),
                  if (_establishment!.email != null)
                    _buildDetailItem(Icons.email, 'Email', _establishment!.email!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Other Details
          _buildDetailItem(Icons.rule, 'Booking Rules', _establishment!.bookingRulesText ?? 'Not specified'),
          _buildDetailItem(Icons.widgets, 'Extra Facilities', _establishment!.extraFacilities ?? 'None'),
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
            stream: FirebaseFirestore.instance.collection('establishments').doc(widget.establishmentId).collection('reviews').orderBy('createdAt', descending: true).snapshots(),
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
                  final reviewData = reviews[index].data() as Map<String, dynamic>;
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
                              Text(reviewData['userName'] ?? 'Anonymous', style: Theme.of(context).textTheme.titleMedium),
                              Text(reviewData['createdAt'] != null ? DateFormat('MMM d, yyyy').format((reviewData['createdAt'] as Timestamp).toDate()) : '', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const SizedBox(height: 5),
                          RatingBarIndicator(
                            rating: (reviewData['rating'] as num?)?.toDouble() ?? 0.0,
                            itemBuilder: (context, index) => const Icon(Icons.star, color: Colors.amber),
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
              onPressed: () => Navigator.pushNamed(context, '/add_review', arguments: {'establishmentId': widget.establishmentId, 'establishmentName': _establishment!.name}),
              child: const Text('Add Review'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(Room room) {
    final isSelected = _selectedRoomId == room.id;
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
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.broken_image, size: 50)),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(room.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildDetailIcon(Icons.person, '${room.elders} Elders'),
                  const SizedBox(width: 16),
                  _buildDetailIcon(Icons.child_care, '${room.children} Children'),
                  const SizedBox(width: 16),
                  _buildDetailIcon(Icons.king_bed, '${room.singleBeds} Single Beds'),
                  const SizedBox(width: 16),
                  _buildDetailIcon(Icons.king_bed, '${room.doubleBeds} Double Beds'),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              // Filtered facilities
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: room.facilities.where((f) => ['wifi', 'ac', 'private pool'].contains(f.toLowerCase()))
                    .map((facility) => Chip(
                          avatar: _getFacilityIcon(facility),
                          label: Text(facility),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'LKR ${room.price.toStringAsFixed(2)}', // Removed "/ night"
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedRoomId = room.id;
                        _selectedRoom = room;
                      });
                    },
                    child: const Text('Select Room'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
  
  Widget _buildHourlyBookingWidget(BuildContext context, String? userId) {
    // ... (rest of the method is the same)
    return const SizedBox();
  }

  Widget _buildDayBookingWidget(BuildContext context, String? userId) {
    // ... (rest of the method is the same)
    return const SizedBox();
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
