import 'package:cloud_firestore/cloud_firestore.dart';

class LocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get all districts
  Stream<List<String>> getDistricts() {
    return _db.collection('establishments').snapshots().map((snapshot) {
      final districts = <String>{};
      for (final doc in snapshot.docs) {
        final district = doc.data()['district'] as String?;
        if (district != null) {
          districts.add(district);
        }
      }
      return districts.toList();
    });
  }

  // Get cities/towns for a specific district
  Stream<List<String>> getCitiesForDistrict(String district) {
    return _db
        .collection('establishments')
        .where('district', isEqualTo: district)
        .snapshots()
        .map((snapshot) {
          final cities = <String>{};
          for (final doc in snapshot.docs) {
            final city = doc.data()['nearestTown'] as String?;
            if (city != null) {
              cities.add(city);
            }
          }
          return cities.toList();
        });
  }

  // Get establishments by location
  Stream<List<String>> getEstablishmentsByLocation(
    String district,
    String city,
  ) {
    return _db
        .collection('establishments')
        .where('district', isEqualTo: district)
        .where('nearestTown', isEqualTo: city)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => doc.data()['name'] as String?)
              .where((name) => name != null)
              .cast<String>()
              .toList();
        });
  }

  // Get establishments with filtering for day booking
  Stream<List<DocumentSnapshot>> getEstablishmentsForDayBooking({
    required String district,
    required String nearestTown,
    required int elderCount,
    required int childCount,
    required List<int> childrenAges,
    required DateTime checkInDate,
    required int numberOfDays,
  }) {
    // First, get establishments in the location
    final establishmentsQuery = _db
        .collection('establishments')
        .where('district', isEqualTo: district)
        .where('nearestTown', isEqualTo: nearestTown)
        .where('bookingType', isEqualTo: 'day')
        .where('approvalStatus', isEqualTo: 'approved');

    return establishmentsQuery.snapshots().asyncMap((
      establishmentSnapshot,
    ) async {
      final establishments = <DocumentSnapshot>[];

      for (final estDoc in establishmentSnapshot.docs) {
        final establishmentId = estDoc.id;

        // Check if establishment has available rooms for the date range
        final hasAvailableRooms = await _hasAvailableRoomsForDateRange(
          establishmentId: establishmentId,
          checkInDate: checkInDate,
          numberOfDays: numberOfDays,
          elderCount: elderCount,
          childCount: childCount,
          childrenAges: childrenAges,
        );

        if (hasAvailableRooms) {
          establishments.add(estDoc);
        }
      }

      return establishments;
    });
  }

  Future<bool> _hasAvailableRoomsForDateRange({
    required String establishmentId,
    required DateTime checkInDate,
    required int numberOfDays,
    required int elderCount,
    required int childCount,
    required List<int> childrenAges,
  }) async {
    try {
      // Get establishment to check max child age
      final establishmentDoc = await _db
          .collection('establishments')
          .doc(establishmentId)
          .get();

      if (!establishmentDoc.exists) {
        return false;
      }

      final establishmentData = establishmentDoc.data() as Map<String, dynamic>;
      final maxChildAge =
          establishmentData['maxChildAge'] as int? ??
          12; // Default max child age

      // Get all rooms for this establishment
      final roomsSnapshot = await _db
          .collection('rooms')
          .where('establishmentId', isEqualTo: establishmentId)
          .get();

      if (roomsSnapshot.docs.isEmpty) {
        return false;
      }

      // Check each room for availability and capacity
      for (final roomDoc in roomsSnapshot.docs) {
        final roomData = roomDoc.data();
        final roomElders = roomData['elders'] as int? ?? 0;
        final roomChildren = roomData['children'] as int? ?? 0;

        // Check capacity
        if (roomElders >= elderCount && roomChildren >= childCount) {
          // Check children ages
          final maxUserChildAge = childrenAges.isNotEmpty
              ? childrenAges.reduce((a, b) => a > b ? a : b)
              : 0;

          if (maxUserChildAge <= maxChildAge) {
            // Check availability for all dates
            bool isAvailable = true;
            for (int i = 0; i < numberOfDays; i++) {
              final checkDate = DateTime(
                checkInDate.year,
                checkInDate.month,
                checkInDate.day,
              ).add(Duration(days: i));

              final bookingQuery = await _db
                  .collection('bookings')
                  .where('roomId', isEqualTo: roomDoc.id)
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
                  )
                  .get();

              if (bookingQuery.docs.isNotEmpty) {
                isAvailable = false;
                break;
              }
            }

            if (isAvailable) {
              return true;
            }
          }
        }
      }

      return false;
    } catch (e) {
      print('Error checking room availability: $e');
      return false;
    }
  }
}
