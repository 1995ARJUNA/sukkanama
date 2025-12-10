import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import '../../core/models/booking_model.dart'; // Import BookingModel

class BookingConfirmationScreen extends StatefulWidget {
  final BookingModel bookingDetails;

  const BookingConfirmationScreen({
    super.key,
    required this.bookingDetails,
  });

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool _rulesAgreed = false;
  bool _isBooking = false;

  Future<void> _confirmBooking() async {
    if (!_rulesAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the rules and regulations.')),
      );
      return;
    }

    setState(() {
      _isBooking = true;
    });

    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in to make a booking.')),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      return;
    }

    try {
      // 1. Generate unique booking ID
      final bookingRef = FirebaseFirestore.instance.collection('bookings').doc();
      final String uniqueBookingId = bookingRef.id;

      // 2. Prepare booking data for QR code
      final qrData = {
        'bookingId': uniqueBookingId,
        'userId': currentUser.uid,
        'establishmentId': widget.bookingDetails.establishmentId,
        'roomId': widget.bookingDetails.roomId,
        'selectedDate': widget.bookingDetails.startDate.toIso8601String(),
        'roomType': widget.bookingDetails.roomType,
      };
      // Convert map to a string for QR code
      final qrDataString = qrData.toString();

      // 3. Generate QR code image
      final qrValidationResult = QrValidator.validate(
        data: qrDataString,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );
      
      final qrCodePainter = QrPainter.withQr(
        qr: qrValidationResult.qrCode!,
        color: const Color(0xFF000000), // Reverted to 'color'
        emptyColor: const Color(0xFFFFFFFF), // Reverted to 'emptyColor'
        gapless: true,
        // Increase the size to ensure good resolution
        // The image will be scaled down by Firebase Storage anyways

      );

      final ui.Image image = await qrCodePainter.toImage(200.0); // Generate at a reasonable size
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // 4. Upload QR code image to Firebase Storage
      final storageRef = FirebaseStorage.instance.ref().child('qrcodes/$uniqueBookingId.png');
      final uploadTask = storageRef.putData(pngBytes);
      final TaskSnapshot taskSnapshot = await uploadTask;
      final String qrCodeUrl = await taskSnapshot.ref.getDownloadURL();

      // 5. Create final BookingModel instance
      final finalBooking = widget.bookingDetails.copyWith(
        id: uniqueBookingId,
        userId: currentUser.uid,
        qrCodeUrl: qrCodeUrl,
        bookingStatus: BookingStatus.pending, // Ensure it's pending initially
        rulesAgreed: true, // Rules are agreed upon confirmation
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // 6. Save booking to Firestore
      await bookingRef.set(finalBooking.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed and QR code generated!')),
        );
        Navigator.of(context).popUntil((route) => route.isFirst); // Go back to home or a success screen
      }
    } catch (e) {
      debugPrint('Error confirming booking: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBooking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Booking'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Details:',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Card(
              elevation: 2,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Establishment: ${widget.bookingDetails.establishmentId}'), // Placeholder
                    Text('Room: ${widget.bookingDetails.roomId}'),
                    Text('Type: ${widget.bookingDetails.roomType}'),
                    Text('Date: ${DateFormat('EEE, MMM d, yyyy').format(widget.bookingDetails.startDate)}'),
                    if (widget.bookingDetails.selectedTime != null)
                      Text('Time: ${widget.bookingDetails.selectedTime}'),
                    if (widget.bookingDetails.numberOfDays != null)
                      Text('Days: ${widget.bookingDetails.numberOfDays}'),
                    Text('Total Price: \$${widget.bookingDetails.totalAmount.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Rules and Regulations:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '1. All bookings are subject to availability.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const Text(
                      '2. Cancellation policy varies by establishment.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const Text(
                      '3. Please carry a valid ID proof for check-in.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const Text(
                      '4. Any damages to property will be charged extra.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const Text(
                      '5. Management reserves the right to refuse service.',
                      style: TextStyle(fontSize: 16),
                    ),
                    // Add more rules as needed
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: _rulesAgreed,
                  onChanged: (bool? newValue) {
                    setState(() {
                      _rulesAgreed = newValue ?? false;
                    });
                  },
                ),
                const Flexible(
                  child: Text(
                    'I agree to the rules and regulations.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isBooking ? null : _confirmBooking, // Disable button when booking
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isBooking
                    ? const CircularProgressIndicator(color: Colors.white) // Show loading indicator
                    : const Text(
                        'Confirm Booking',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
