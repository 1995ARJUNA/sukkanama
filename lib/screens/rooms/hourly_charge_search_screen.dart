import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'search_results_screen.dart';

class HourlyChargeSearchScreen extends StatefulWidget {
  static const String routeName = '/hourly_charge_search';

  const HourlyChargeSearchScreen({super.key});

  @override
  State<HourlyChargeSearchScreen> createState() => _HourlyChargeSearchScreenState();
}

class _HourlyChargeSearchScreenState extends State<HourlyChargeSearchScreen> {
  final TextEditingController _locationController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)), // 1 year from now
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _searchRooms() {
    if (_locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a location.')),
      );
      return;
    }

    // Navigate to the hourly search result screen
    // The route '/hourly_search_result' is already defined in main.dart
    Navigator.pushNamed(
      context,
      SearchResultsScreen.routeName,
      arguments: {
        'searchType': SearchType.hourly,
        'selectedLocation': _locationController.text,
        'selectedDate': _selectedDate,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Hourly Charge Rooms'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location (Nearest Town)',
                hintText: 'e.g., Colombo, Kandy',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a location';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(
                DateFormat('dd/MM/yyyy').format(_selectedDate),
              ),
              trailing: const Icon(Icons.edit),
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _searchRooms,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Search Rooms',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
