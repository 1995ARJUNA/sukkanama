import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sukkanama/core/services/location_service.dart';
import 'package:sukkanama/core/models/establishment.dart';
import 'package:sukkanama/widgets/establishment_card.dart';
import 'package:sukkanama/screens/rooms/search_results_screen.dart';

class DaySearchResultScreen extends StatefulWidget {
  final String? district;
  final String? nearestCity;
  final int? elderCount;
  final int? childCount;
  final List<int>? childrenAges;
  final DateTime? checkInDate;
  final int? numberOfDays;
  final DateTime? checkoutDate;

  const DaySearchResultScreen({
    super.key,
    this.district,
    this.nearestCity,
    this.elderCount,
    this.childCount,
    this.childrenAges,
    this.checkInDate,
    this.numberOfDays,
    this.checkoutDate,
  });

  @override
  State<DaySearchResultScreen> createState() => _DaySearchResultScreenState();
}

class _DaySearchResultScreenState extends State<DaySearchResultScreen> {
  final LocationService _locationService = LocationService();

  late DateTime _currentCheckInDate;
  late int _currentNumberOfDays;
  late DateTime _currentCheckoutDate;
  late String _currentDistrict;
  late String _currentCity;
  late int _currentElderCount;
  late int _currentChildCount;
  late List<int> _currentChildrenAges;

  late Stream<List<DocumentSnapshot>> _establishmentsStream;

  @override
  void initState() {
    super.initState();

    // Initialize with provided parameters or defaults
    _currentCheckInDate = widget.checkInDate ?? DateTime.now();
    _currentNumberOfDays = widget.numberOfDays ?? 1;
    _currentCheckoutDate =
        widget.checkoutDate ?? _currentCheckInDate.add(const Duration(days: 1));
    _currentDistrict = widget.district ?? '';
    _currentCity = widget.nearestCity ?? '';
    _currentElderCount = widget.elderCount ?? 1;
    _currentChildCount = widget.childCount ?? 0;
    _currentChildrenAges = widget.childrenAges ?? [];

    // Start with initial stream
    _establishmentsStream = _locationService.getEstablishmentsForDayBooking(
      district: _currentDistrict,
      nearestTown: _currentCity,
      elderCount: _currentElderCount,
      childCount: _currentChildCount,
      childrenAges: _currentChildrenAges,
      checkInDate: _currentCheckInDate,
      numberOfDays: _currentNumberOfDays,
    );
  }

  void _changeDate(int days) {
    setState(() {
      _currentCheckInDate = _currentCheckInDate.add(Duration(days: days));
      _currentCheckoutDate = _currentCheckInDate.add(
        Duration(days: _currentNumberOfDays),
      );

      // Update stream with new date
      _establishmentsStream = _locationService.getEstablishmentsForDayBooking(
        district: _currentDistrict,
        nearestTown: _currentCity,
        elderCount: _currentElderCount,
        childCount: _currentChildCount,
        childrenAges: _currentChildrenAges,
        checkInDate: _currentCheckInDate,
        numberOfDays: _currentNumberOfDays,
      );
    });
  }

  void _changeLocation() {
    // Navigate back to booking screen to change location
    Navigator.pop(context);
  }

  void _editNumberOfDays() {
    // Navigate back to booking screen to change number of days
    Navigator.pop(context);
  }

  void _editGuests() {
    // Navigate back to booking screen to change guest details
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Establishments'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Enhanced Header with all booking details
          Card(
            margin: const EdgeInsets.all(16.0),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Section
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            Text(
                              '$_currentDistrict, $_currentCity',
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: _changeLocation,
                      ),
                    ],
                  ),

                  const Divider(height: 20),

                  // Date Section
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Check-in / Check-out',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            Text(
                              '${DateFormat('MMM d, yyyy').format(_currentCheckInDate)} - ${DateFormat('MMM d, yyyy').format(_currentCheckoutDate)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_left),
                            onPressed: () => _changeDate(-1),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_right),
                            onPressed: () => _changeDate(1),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 18),
                            onPressed: _editNumberOfDays,
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Divider(height: 20),

                  // Guests Section
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Guests',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            Text(
                              '$_currentElderCount Elders, $_currentChildCount Children',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (_currentChildrenAges.isNotEmpty)
                              Text(
                                'Ages: ${_currentChildrenAges.join(', ')}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18),
                        onPressed: _editGuests,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // List of Establishment Cards
          Expanded(
            child: StreamBuilder<List<DocumentSnapshot>>(
              stream: _establishmentsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No establishments found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search criteria',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final establishmentDoc = snapshot.data![index];
                    final establishmentData =
                        establishmentDoc.data() as Map<String, dynamic>;

                    // Create Establishment object from document data
                    final establishment = Establishment(
                      id: establishmentDoc.id,
                      name: establishmentData['name'] ?? '',
                      address: establishmentData['address'] ?? '',
                      ownerUid: establishmentData['ownerUid'] ?? '',
                      type: establishmentData['type'] ?? '',
                      regNo: establishmentData['regNo'] ?? '',
                      verifiedStatus:
                          establishmentData['verifiedStatus'] ?? 'non',
                      province: establishmentData['province'] ?? '',
                      district: establishmentData['district'] ?? '',
                      nearestTown: establishmentData['nearestTown'] ?? '',
                      voiceNo: establishmentData['voiceNo'] ?? '',
                      whatsappNo: establishmentData['whatsappNo'] ?? '',
                      landlineNo: establishmentData['landlineNo'] ?? '',
                      googleLocationAddress:
                          establishmentData['googleLocationAddress'] ?? '',
                      latitude: (establishmentData['latitude'] as num?)
                          ?.toDouble(),
                      longitude: (establishmentData['longitude'] as num?)
                          ?.toDouble(),
                      email: establishmentData['email'],
                      images: List<String>.from(
                        establishmentData['images'] ?? [],
                      ),
                      bookingType: establishmentData['bookingType'] ?? 'day',
                      dayBookingCheckinTime:
                          establishmentData['dayBookingCheckinTime'],
                      dayBookingCheckoutTime:
                          establishmentData['dayBookingCheckoutTime'],
                      hourlyBookingStartTime:
                          establishmentData['hourlyBookingStartTime'],
                      hourlyBookingEndTime:
                          establishmentData['hourlyBookingEndTime'],
                      maintenanceTime: establishmentData['maintenanceTime'],
                      canBookRoomsSeparately:
                          establishmentData['canBookRoomsSeparately'] ?? true,
                      foodAndBeveragesAvailable:
                          establishmentData['foodAndBeveragesAvailable'] ??
                          false,
                      menuCardUrl: establishmentData['menuCardUrl'],
                      extraHeadFee:
                          (establishmentData['extraHeadFee'] as num?)
                              ?.toDouble() ??
                          0.0,
                      bookingAdvancePercentage:
                          (establishmentData['bookingAdvancePercentage']
                                  as num?)
                              ?.toDouble() ??
                          0.0,
                      bookingWindowDays:
                          establishmentData['bookingWindowDays'] ?? 30,
                      cancellationPolicyDays:
                          establishmentData['cancellationPolicyDays'] ?? 0,
                      cancellationRefundPercentage:
                          (establishmentData['cancellationRefundPercentage']
                                  as num?)
                              ?.toDouble() ??
                          0.0,
                      bookingRulesText: establishmentData['bookingRulesText'],
                      bookingRulesUrl: establishmentData['bookingRulesUrl'],
                      extraFacilities: establishmentData['extraFacilities'],
                      bankAccountNumber: establishmentData['bankAccountNumber'],
                      bankName: establishmentData['bankName'],
                      bankBranch: establishmentData['bankBranch'],
                      approvalStatus:
                          establishmentData['approvalStatus'] ?? 'pending',
                    );

                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/establishment_detail',
                          arguments: {
                            'establishmentId': establishment.id,
                            'searchType': SearchType.day,
                            'selectedDate': _currentCheckInDate,
                            'numberOfDays': _currentNumberOfDays,
                            'checkoutDate': _currentCheckoutDate,
                            'elderCount': _currentElderCount,
                            'childCount': _currentChildCount,
                            'childrenAges': _currentChildrenAges,
                            'district': _currentDistrict,
                            'nearestCity': _currentCity,
                          },
                        );
                      },
                      child: EstablishmentCard(establishment: establishment),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
