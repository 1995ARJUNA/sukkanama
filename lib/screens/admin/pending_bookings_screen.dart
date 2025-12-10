import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/models/booking_model.dart';

class PendingBookingsScreen extends StatefulWidget {
  const PendingBookingsScreen({super.key});

  @override
  State<PendingBookingsScreen> createState() => _PendingBookingsScreenState();
}

class _PendingBookingsScreenState extends State<PendingBookingsScreen> {
  final Map<String, TextEditingController> _contactControllers = {};
  final Map<String, TextEditingController> _whatsappControllers = {};

  @override
  void dispose() {
    _contactControllers.forEach((key, value) => value.dispose());
    _whatsappControllers.forEach((key, value) => value.dispose());
    super.dispose();
  }

  Future<void> _temporaryConfirmBooking(String bookingId) async {
    final contact = _contactControllers[bookingId]?.text.trim();
    final whatsapp = _whatsappControllers[bookingId]?.text.trim();

    if (contact == null || contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter owner contact number.')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
        'bookingStatus': BookingStatus.temporaryConfirm.toShortString(),
        'ownerContact': contact,
        'ownerWhatsapp': whatsapp,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking temporarily confirmed!')),
        );
      }
    } catch (e) {
      debugPrint('Error temporary confirming booking: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to temporarily confirm booking: $e')),
        );
      }
    }
  }

  Future<void> _confirmBooking(String bookingId) async {
    try {
      final bookingRef = FirebaseFirestore.instance.collection('bookings').doc(bookingId);

      // Start a transaction to ensure atomicity
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final bookingSnapshot = await transaction.get(bookingRef);
        if (!bookingSnapshot.exists) {
          throw Exception('Booking not found!');
        }
        final booking = BookingModel.fromDoc(bookingSnapshot);

        // Update booking status
        transaction.update(bookingRef, {
          'bookingStatus': BookingStatus.confirmed.toShortString(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Create room locks for the booking duration if it is a day booking
        if (booking.roomType == 'day' && booking.numberOfDays != null && booking.numberOfDays! > 0) {
          for (int i = 0; i < booking.numberOfDays!; i++) {
            final lockDate = booking.startDate.add(Duration(days: i));
            final lockDateString = DateFormat('yyyy-MM-dd').format(lockDate);

            // Correct path for top-level rooms collection
            final lockRef = FirebaseFirestore.instance
                .collection('rooms')
                .doc(booking.roomId)
                .collection('room_locks')
                .doc(lockDateString);

            transaction.set(lockRef, {
              'lockDate': Timestamp.fromDate(lockDate),
              'bookingId': bookingId,
              'establishmentId': booking.establishmentId,
              'roomId': booking.roomId,
            });
          }
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed and rooms locked!')),
        );
      }
    } catch (e) {
      debugPrint('Error confirming booking: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to confirm booking: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Bookings'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('bookingStatus', whereIn: [BookingStatus.pending.toShortString(), BookingStatus.temporaryConfirm.toShortString()])
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No pending bookings.'));
          }

          final bookings = snapshot.data!.docs.map((doc) => BookingModel.fromDoc(doc)).toList();

          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              
              _contactControllers.putIfAbsent(booking.id, () => TextEditingController(text: booking.ownerContact));
              _whatsappControllers.putIfAbsent(booking.id, () => TextEditingController(text: booking.ownerWhatsapp));

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking ID: ${booking.id}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('User: ${booking.userId}'), // TODO: Fetch actual user name/email
                      Text('Establishment: ${booking.establishmentId}'), // TODO: Fetch actual establishment name
                      Text('Room: ${booking.roomId}'),
                      Text('Type: ${booking.roomType}'),
                      Text('Date: ${DateFormat('EEE, MMM d, yyyy').format(booking.startDate)}'),
                      if (booking.selectedTime != null)
                        Text('Time: ${booking.selectedTime}'),
                      if (booking.numberOfDays != null)
                        Text('Days: ${booking.numberOfDays}'),
                      Text('Total Price: \$${booking.totalAmount.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      Text(
                        'Status: ${booking.bookingStatus.toShortString().toUpperCase()}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: booking.bookingStatus == BookingStatus.pending
                                  ? Colors.orange
                                  : booking.bookingStatus == BookingStatus.temporaryConfirm
                                      ? Colors.blue
                                      : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (booking.bookingStatus == BookingStatus.pending) ...[
                        TextField(
                          controller: _contactControllers[booking.id],
                          decoration: const InputDecoration(
                            labelText: 'Owner Contact No.',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _whatsappControllers[booking.id],
                          decoration: const InputDecoration(
                            labelText: 'Owner WhatsApp No. (Optional)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _temporaryConfirmBooking(booking.id),
                            child: const Text('Temporary Confirm'),
                          ),
                        ),
                      ],
                      if (booking.bookingStatus == BookingStatus.temporaryConfirm) ...[
                        if (booking.paySlipUrl != null && booking.paySlipUrl!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/payslip_viewer',
                                    arguments: {'payslipUrl': booking.paySlipUrl!},
                                  );
                                },
                                icon: const Icon(Icons.receipt),
                                label: const Text('View Pay Slip'),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _confirmBooking(booking.id), // New confirm method
                            child: const Text('Confirm Booking'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}