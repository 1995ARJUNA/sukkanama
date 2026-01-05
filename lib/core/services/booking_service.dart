import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import '../models/booking_model.dart';
import '../models/establishment.dart';
import '../models/room_model.dart';

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Create a new booking
  Future<String> createBooking({
    required String establishmentId,
    required String roomId,
    required String roomType,
    required DateTime startDate,
    required DateTime endDate,
    required double totalAmount,
    required int numberOfDays,
    String? selectedTime,
    required String establishmentName,
    required String roomName,
    // New enhanced booking fields
    int? userElderCount,
    int? userChildCount,
    List<int>? childrenAges,
    int? extraHeadCount,
    double? extraHeadFee,
    double? totalBookingAmount,
    double? advanceAmount,
    String? nearestCity,
    String? district,
  }) async {
    try {
      final User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Generate unique booking ID
      final bookingRef = _db.collection('bookings').doc();
      final String bookingId = bookingRef.id;

      // Prepare booking data for QR code
      final qrData = {
        'bookingId': bookingId,
        'userId': currentUser.uid,
        'establishmentId': establishmentId,
        'roomId': roomId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'roomType': roomType,
        'establishmentName': establishmentName,
        'roomName': roomName,
        'userElderCount': userElderCount,
        'userChildCount': userChildCount,
        'childrenAges': childrenAges,
        'extraHeadCount': extraHeadCount,
        'totalBookingAmount': totalBookingAmount,
        'nearestCity': nearestCity,
        'district': district,
      };

      final qrDataString = qrData.toString();

      // QR code data for display purposes only (no storage)
      String qrCodeData = qrDataString;

      // Create booking model with enhanced fields
      final booking = BookingModel(
        id: bookingId,
        userId: currentUser.uid,
        establishmentId: establishmentId,
        roomId: roomId,
        roomType: roomType,
        startDate: startDate,
        endDate: endDate,
        bookingStatus: BookingStatus.pending,
        totalAmount: totalAmount,
        createdAt: DateTime.now(),
        selectedTime: selectedTime,
        numberOfDays: numberOfDays,
        qrCodeUrl: qrCodeData, // Store QR data for display
        rulesAgreed: true,
        // New enhanced booking fields
        userElderCount: userElderCount,
        userChildCount: userChildCount,
        childrenAges: childrenAges,
        extraHeadCount: extraHeadCount,
        extraHeadFee: extraHeadFee,
        totalBookingAmount: totalBookingAmount,
        advanceAmount: advanceAmount,
        nearestCity: nearestCity,
        district: district,
      );

      // Save to Firestore
      await bookingRef.set(booking.toMap());

      return bookingId;
    } catch (e) {
      debugPrint('Error creating booking: $e');
      throw Exception('Failed to create booking: $e');
    }
  }

  // Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await _db.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        return BookingModel.fromDoc(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching booking: $e');
      return null;
    }
  }

  // Get bookings by user ID
  Stream<List<BookingModel>> getBookingsByUserId(String userId) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => BookingModel.fromDoc(doc)).toList(),
        );
  }

  // Get bookings by establishment ID
  Stream<List<BookingModel>> getBookingsByEstablishmentId(
    String establishmentId,
  ) {
    return _db
        .collection('bookings')
        .where('establishmentId', isEqualTo: establishmentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => BookingModel.fromDoc(doc)).toList(),
        );
  }

  // Update booking status
  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus status,
  ) async {
    try {
      await _db.collection('bookings').doc(bookingId).update({
        'bookingStatus': status.toShortString(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      debugPrint('Error updating booking status: $e');
      throw Exception('Failed to update booking status');
    }
  }

  // Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      await updateBookingStatus(bookingId, BookingStatus.cancelled);
    } catch (e) {
      debugPrint('Error cancelling booking: $e');
      throw Exception('Failed to cancel booking');
    }
  }

  // Confirm booking (for establishment owners)
  Future<void> confirmBooking(String bookingId) async {
    try {
      await updateBookingStatus(bookingId, BookingStatus.confirmed);
    } catch (e) {
      debugPrint('Error confirming booking: $e');
      throw Exception('Failed to confirm booking');
    }
  }

  // Check room availability for specific dates
  Future<bool> isRoomAvailable(
    String roomId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final QuerySnapshot snapshot = await _db
          .collection('bookings')
          .where('roomId', isEqualTo: roomId)
          .where('startDate', isLessThanOrEqualTo: endDate)
          .where('endDate', isGreaterThanOrEqualTo: startDate)
          .where(
            'bookingStatus',
            whereIn: ['pending', 'temporaryConfirm', 'confirmed', 'checkedIn'],
          )
          .get();

      return snapshot.docs.isEmpty;
    } catch (e) {
      debugPrint('Error checking room availability: $e');
      return false;
    }
  }
}
