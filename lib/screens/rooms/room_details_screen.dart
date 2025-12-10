import 'package:flutter/material.dart';
import 'package:sukkanama/core/models/room_model.dart';

class RoomDetailsScreen extends StatelessWidget {
  static const String routeName = '/room_details';

  final Room room;

  const RoomDetailsScreen({
    super.key,
    required this.room,
  });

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
        title: Text(room.name),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (room.imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Image.network(
                    room.imageUrl,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      height: 250,
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.broken_image, size: 50)),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                room.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 16),
              Divider(thickness: 1, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'Facilities',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: room.facilities.map((facility) {
                  return Chip(
                    avatar: _getFacilityIcon(facility),
                    label: Text(facility),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'LKR ${room.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Implement booking logic here
                    debugPrint('Book Now for ${room.name}');
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Book Now',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
