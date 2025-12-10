import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DayBookingScreen extends StatefulWidget {
  const DayBookingScreen({super.key});

  @override
  State<DayBookingScreen> createState() => _DayBookingScreenState();
}

class _DayBookingScreenState extends State<DayBookingScreen> {
  String? _selectedLocation;
  DateTime _checkInDate = DateTime.now();
  int _numberOfDays = 1;

  Future<void> _selectCheckInDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _checkInDate) {
      setState(() {
        _checkInDate = picked;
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
    // Navigate to DaySearchResultScreen with selected location, check-in date, and number of days
    Navigator.pushNamed(
      context,
      '/day_search_result',
      arguments: {
        'selectedLocation': _selectedLocation,
        'checkInDate': _checkInDate,
        'numberOfDays': _numberOfDays,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Day Charge Room'),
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

            // Number of Days Selection
            InputDecorator(
              decoration: InputDecoration(
                labelText: 'Number of Days (1-5)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _numberOfDays,
                  isExpanded: true,
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _numberOfDays = newValue;
                      });
                    }
                  },
                  items: List.generate(5, (index) => index + 1)
                      .map<DropdownMenuItem<int>>((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value day${value > 1 ? 's' : ''}'),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Check-in Date Selection
            InputDecorator(
              decoration: InputDecoration(
                labelText: 'Check-in Date',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectCheckInDate(context),
                ),
              ),
              child: Text(
                DateFormat('EEEE, MMM d, yyyy').format(_checkInDate),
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