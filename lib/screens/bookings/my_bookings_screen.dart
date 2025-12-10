import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../core/models/booking_model.dart';
import 'package:url_launcher/url_launcher.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Bookings')),
        body: const Center(child: Text('Please log in to view your bookings.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('userId', isEqualTo: userId)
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
            return const Center(child: Text('You have no bookings yet.'));
          }

          final bookings = snapshot.data!.docs.map((doc) => BookingModel.fromDoc(doc)).toList();

          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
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
                      FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance.collection('establishments').doc(booking.establishmentId).get(),
                        builder: (context, establishmentSnapshot) {
                          if (establishmentSnapshot.connectionState == ConnectionState.waiting) {
                            return const Text('Establishment: Loading...');
                          }
                          if (establishmentSnapshot.hasError || !establishmentSnapshot.hasData || !establishmentSnapshot.data!.exists) {
                            return const Text('Establishment: Not Found');
                          }
                          final establishmentData = establishmentSnapshot.data!.data() as Map<String, dynamic>;
                          return Text('Establishment: ${establishmentData['name'] ?? 'N/A'}');
                        },
                      ),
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
                          color: booking.bookingStatus == BookingStatus.confirmed
                              ? Colors.green
                              : booking.bookingStatus == BookingStatus.pending
                                  ? Colors.orange
                                  : Colors.blue, // For temporary_confirm
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Owner Contact Info
                      if (booking.ownerContact != null && booking.ownerContact!.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.phone, size: 18),
                            const SizedBox(width: 8),
                            Text('Owner: ${booking.ownerContact}'),
                          ],
                        ),
                      if (booking.ownerWhatsapp != null && booking.ownerWhatsapp!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final whatsappUrl = "whatsapp://send?phone=${booking.ownerWhatsapp}";
                              if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                                await launchUrl(Uri.parse(whatsappUrl));
                              } else {
                                if (!ScaffoldMessenger.of(context).mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Could not launch WhatsApp')),
                                );
                              }
                            },
                            icon: const Icon(Icons.message), // Placeholder icon
                            label: const Text('WhatsApp Owner'),
                          ),
                        ),
                      
                      // Action buttons based on status
                      if (booking.bookingStatus == BookingStatus.temporaryConfirm) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/add_pay_slip',
                                arguments: {'bookingId': booking.id},
                              );
                            },
                            child: const Text('Add Pay Slip'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              // TODO: Card payment functionality (placeholder)
                              debugPrint('Card Payment for ${booking.id}');
                            },
                            child: const Text('Pay with Card (Coming Soon)'),
                          ),
                        ),
                      ],
                      if (booking.bookingStatus == BookingStatus.confirmed && booking.qrCodeUrl != null) ...[
                        const SizedBox(height: 16),
                        Center(
                          child: Column(
                            children: [
                              Text('Booking QR Code:', style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 8),
                              Image.network(
                                booking.qrCodeUrl!,
                                width: 150,
                                height: 150,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 150),
                              ),
                            ],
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
