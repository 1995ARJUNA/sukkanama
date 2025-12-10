import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HourlyBookingScreen extends StatefulWidget {
  const HourlyBookingScreen({super.key});

  @override
  State<HourlyBookingScreen> createState() => _HourlyBookingScreenState();
}

class _HourlyBookingScreenState extends State<HourlyBookingScreen> {
  String? _selectedLocation;
  DateTime _selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _searchRooms() {
    if (_selectedLocation == null || _selectedLocation!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a location')),
      );
      return;
    }
    // Navigate to HourlySearchResultScreen with selected location and date
    Navigator.pushNamed(
      context,
      '/hourly_search_result',
      arguments: {
        'selectedLocation': _selectedLocation,
        'selectedDate': _selectedDate,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Hourly Room'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Location Selection
            GestureDetector(
              onTap: () {
                // TODO: Implement location selection with suggestions from 'establishment collection'
                debugPrint('Select Location tapped');
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                child: Text(
                  _selectedLocation ?? 'Select Nearest City',
                  style: TextStyle(
                    fontSize: 16,
                    color: _selectedLocation == null ? Colors.grey : Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Date Selection
            InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ),
              child: Text(
                DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 30),

            // Search Button
            ElevatedButton(
              onPressed: _searchRooms,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Search',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
