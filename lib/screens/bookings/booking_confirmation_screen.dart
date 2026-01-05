import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/models/establishment.dart';
import '../../core/models/booking_model.dart';
import '../../core/services/booking_service.dart';
import '../../providers/auth_provider.dart';

class BookingConfirmationScreen extends StatefulWidget {
  static const String routeName = '/booking_confirmation';

  final String establishmentId;
  final String roomId;
  final String roomType;
  final DateTime startDate;
  final DateTime endDate;
  final double totalAmount;
  final int numberOfDays;
  final String establishmentName;
  final String roomName;
  final String? selectedTime;

  const BookingConfirmationScreen({
    super.key,
    required this.establishmentId,
    required this.roomId,
    required this.roomType,
    required this.startDate,
    required this.endDate,
    required this.totalAmount,
    required this.numberOfDays,
    required this.establishmentName,
    required this.roomName,
    this.selectedTime,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  late final BookingService _bookingService;
  bool _rulesAgreed = false;
  bool _isLoading = false;
  Establishment? _establishment;

  @override
  void initState() {
    super.initState();
    _bookingService = BookingService();
    _fetchEstablishmentDetails();
  }

  Future<void> _fetchEstablishmentDetails() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('establishments')
          .doc(widget.establishmentId)
          .get();
      if (doc.exists) {
        setState(() {
          _establishment = Establishment.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
        });
      }
    } catch (e) {
      debugPrint('Error fetching establishment: $e');
    }
  }

  Future<void> _confirmBooking() async {
    if (!_rulesAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the rules and regulations.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bookingId = await _bookingService.createBooking(
        establishmentId: widget.establishmentId,
        roomId: widget.roomId,
        roomType: widget.roomType,
        startDate: widget.startDate,
        endDate: widget.endDate,
        totalAmount: widget.totalAmount,
        numberOfDays: widget.numberOfDays,
        selectedTime: widget.selectedTime,
        establishmentName: widget.establishmentName,
        roomName: widget.roomName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed successfully!')),
        );

        // Navigate to booking details
        Navigator.pushReplacementNamed(
          context,
          '/booking_details',
          arguments: bookingId,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: _establishment == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking Summary',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  // Booking Details Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.establishmentName,
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.roomName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Check-in: ${DateFormat('MMM d, yyyy').format(widget.startDate)}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Check-out: ${DateFormat('MMM d, yyyy').format(widget.endDate)}',
                              ),
                            ],
                          ),
                          if (widget.selectedTime != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 16),
                                const SizedBox(width: 8),
                                Text('Time: ${widget.selectedTime}'),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Amount:'),
                              Text(
                                'LKR ${widget.totalAmount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Establishment Contact Info
                  if (_establishment != null) ...[
                    Text(
                      'Contact Establishment',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _establishment!.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(_establishment!.address),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _launchCaller(_establishment!.voiceNo),
                                    icon: const Icon(Icons.call),
                                    label: const Text('Call'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue[600],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _launchWhatsApp(
                                      _establishment!.whatsappNo,
                                    ),
                                    icon: const Icon(Icons.chat),
                                    label: const Text('WhatsApp'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green[600],
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Rules and Regulations
                  Text(
                    'Rules and Regulations',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),

                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_establishment?.bookingRulesText != null &&
                              _establishment!.bookingRulesText!.isNotEmpty)
                            Text(
                              _establishment!.bookingRulesText!,
                              style: const TextStyle(height: 1.5),
                            )
                          else
                            const Text(
                              'Please follow the establishment rules and regulations.\n'
                              '• Check-in time: 2:00 PM\n'
                              '• Check-out time: 12:00 PM\n'
                              '• No smoking inside rooms\n'
                              '• No pets allowed\n'
                              '• Please maintain silence after 10:00 PM',
                              style: TextStyle(height: 1.5),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Agreement Checkbox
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
                      const Expanded(
                        child: Text(
                          'I agree to the rules and regulations and confirm this booking.',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Confirm Booking Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _confirmBooking,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Theme.of(context).primaryColor,
                      ),
                      child: _isLoading
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(width: 12),
                                Text('Confirming Booking...'),
                              ],
                            )
                          : const Text(
                              'Confirm Booking',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
