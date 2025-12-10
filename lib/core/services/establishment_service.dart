import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // Added for debugPrint
import '../models/establishment.dart';
import '../../screens/rooms/search_results_screen.dart';

class EstablishmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Method to get a unique list of districts from all establishments
  Future<List<String>> getDistricts() async {
    try {
      QuerySnapshot snapshot = await _db.collection('establishments').get();
      final List<String> districts = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['district'] as String)
          .where((district) => district.isNotEmpty)
          .toSet()
          .toList();
      return districts;
    } catch (e) {
      debugPrint('Error fetching districts: $e');
      return [];
    }
  }

  // Method to get a unique list of nearest towns for a given district
  Future<List<String>> getNearestTowns(String district) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('establishments')
          .where('district', isEqualTo: district)
          .get();
      final List<String> towns = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['nearestTown'] as String)
          .where((town) => town.isNotEmpty)
          .toSet()
          .toList();
      return towns;
    } catch (e) {
      debugPrint('Error fetching nearest towns for $district: $e');
      return [];
    }
  }

  Stream<List<Establishment>> searchEstablishments({
    required String location,
    required DateTime date,
    required SearchType searchType,
    int? numberOfDays,
  }) {
    Query query = _db
        .collection('establishments')
        .where('nearestTown', isEqualTo: location.trim())
        .where('approvalStatus', isEqualTo: 'approved');

    if (searchType == SearchType.day) {
      query = query.where('bookingType', isEqualTo: 'day');
    } else if (searchType == SearchType.hourly) {
      query = query.where('bookingType', isEqualTo: 'hourly');
    }

    return query.snapshots().asyncMap((snapshot) async {
      List<Establishment> establishments = [];
      for (var doc in snapshot.docs) {
        var establishment =
            Establishment.fromMap(doc.data() as Map<String, dynamic>, doc.id);

        int availableRooms = await _checkAvailability(
            establishment.id, date, numberOfDays ?? 1, searchType);

        if (availableRooms > 0) {
          establishment.availableRoomCount = availableRooms;
          establishments.add(establishment);
        }
      }
      return establishments;
    });
  }

  Future<Establishment?> getEstablishmentById(String establishmentId) async {
    final doc =
        await _db.collection('establishments').doc(establishmentId).get();
    if (doc.exists) {
      return Establishment.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<int> _checkAvailability(String establishmentId, DateTime startDate,
      int numberOfDays, SearchType searchType) async {
    if (searchType == SearchType.hourly) {
      // Hourly logic remains complex and may need a dedicated implementation.
      // For now, we assume if it's hourly, it's available, as per original logic.
      // A true implementation would check for overlapping hourly bookings.
      final roomsSnapshot = await _db
          .collection('rooms')
          .where('establishmentId', isEqualTo: establishmentId)
          .get();
      return roomsSnapshot.docs.length;
    } else {
      // Correctly query the top-level 'rooms' collection.
      final roomsSnapshot = await _db
          .collection('rooms')
          .where('establishmentId', isEqualTo: establishmentId)
          .get();

      final totalRooms = roomsSnapshot.docs.length;

      if (totalRooms == 0) {
        return 0;
      }

      List<Future<QuerySnapshot>> lockChecks = [];

      for (int i = 0; i < numberOfDays; i++) {
        DateTime checkDate =
            DateTime(startDate.year, startDate.month, startDate.day)
                .add(Duration(days: i));

        // This collection group query remains correct, as it searches all 'room_locks' collections.
        Future<QuerySnapshot> dayLockCheck = _db
            .collectionGroup('room_locks')
            .where('establishmentId', isEqualTo: establishmentId)
            .where('lockDate', isEqualTo: Timestamp.fromDate(checkDate))
            .get();

        lockChecks.add(dayLockCheck);
      }

      final lockedDaysSnapshots = await Future.wait(lockChecks);

      int maxLockedRooms = 0;
      for (var snapshot in lockedDaysSnapshots) {
        if (snapshot.docs.length > maxLockedRooms) {
          maxLockedRooms = snapshot.docs.length;
        }
      }

      final availableRooms = totalRooms - maxLockedRooms;
      return availableRooms > 0 ? availableRooms : 0;
    }
  }
}
