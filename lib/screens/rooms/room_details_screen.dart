import 'package:flutter/material.dart';
import 'package:sukkanama/core/models/room_model.dart';

class RoomDetailsScreen extends StatefulWidget {
  static const String routeName = '/room_details';

  final Room room;

  const RoomDetailsScreen({super.key, required this.room});

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

  Widget _buildDetailIcon(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[800])),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Details'),
            Tab(text: 'Pricing'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildOverviewTab(), _buildDetailsTab(), _buildPricingTab()],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room Image
          if (widget.room.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(
                widget.room.imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  height: 220,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 50),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Room Name and Price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.room.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                'LKR ${widget.room.price.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Room Specifications
          Row(
            children: [
              _buildDetailIcon(Icons.person, '${widget.room.elders} Elders'),
              const SizedBox(width: 16),
              _buildDetailIcon(
                Icons.child_care,
                '${widget.room.children} Children',
              ),
              const SizedBox(width: 16),
              _buildDetailIcon(
                Icons.king_bed,
                '${widget.room.singleBeds} Single',
              ),
              const SizedBox(width: 16),
              _buildDetailIcon(
                Icons.king_bed,
                '${widget.room.doubleBeds} Double',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: widget.room.status == 'available'
                  ? Colors.green[100]
                  : Colors.red[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.room.status.toUpperCase(),
              style: TextStyle(
                color: widget.room.status == 'available'
                    ? Colors.green[700]
                    : Colors.red[700],
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Description
          Text(
            'Room Description',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'This is a beautifully designed room with modern amenities and comfortable furnishings. Perfect for a relaxing stay.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 32),

          // Book Now Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigate back to establishment detail with room selected
                Navigator.pop(context);
                // TODO: Implement booking logic
                debugPrint('Book Now for ${widget.room.name}');
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Select Room', style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room Specifications',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Room Details Card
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
                  _buildDetailRow(
                    Icons.person,
                    'Maximum Adults',
                    '${widget.room.elders}',
                  ),
                  const Divider(height: 16),
                  _buildDetailRow(
                    Icons.child_care,
                    'Maximum Children',
                    '${widget.room.children}',
                  ),
                  const Divider(height: 16),
                  _buildDetailRow(
                    Icons.king_bed,
                    'Single Beds',
                    '${widget.room.singleBeds}',
                  ),
                  const Divider(height: 16),
                  _buildDetailRow(
                    Icons.king_bed,
                    'Double Beds',
                    '${widget.room.doubleBeds}',
                  ),
                  const Divider(height: 16),
                  _buildDetailRow(
                    Icons.meeting_room,
                    'Room Status',
                    widget.room.status,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(
            'Available Facilities',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Facilities Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.2,
            ),
            itemCount: widget.room.facilities.length,
            itemBuilder: (context, index) {
              final facility = widget.room.facilities[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _getFacilityIcon(facility),
                      const SizedBox(height: 4),
                      Text(
                        facility,
                        style: const TextStyle(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPricingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pricing Details',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          // Base Price Card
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Base Price per Night',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'LKR ${widget.room.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Includes basic amenities and services',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Additional Charges
          Text(
            'Additional Charges',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPricingRow('Extra Head Fee', 'LKR 500.00'),
                  const Divider(height: 16),
                  _buildPricingRow(
                    'Late Check-out (after 12 PM)',
                    'LKR 1,000.00',
                  ),
                  const Divider(height: 16),
                  _buildPricingRow(
                    'Early Check-in (before 2 PM)',
                    'LKR 1,000.00',
                  ),
                  const Divider(height: 16),
                  _buildPricingRow('Additional Bed', 'LKR 1,500.00'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Booking Policy
          Text('Booking Policy', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '• 50% advance payment required for booking confirmation',
                    style: TextStyle(height: 1.5),
                  ),
                  Text(
                    '• Full payment required 24 hours before check-in',
                    style: TextStyle(height: 1.5),
                  ),
                  Text(
                    '• Cancellation free up to 48 hours before check-in',
                    style: TextStyle(height: 1.5),
                  ),
                  Text(
                    '• 50% refund for cancellations within 48 hours',
                    style: TextStyle(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Final CTA
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                debugPrint('Book Now for ${widget.room.name}');
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Book This Room',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPricingRow(String label, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          price,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
