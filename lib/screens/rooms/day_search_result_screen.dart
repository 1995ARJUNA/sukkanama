import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:sukkanama/dummy_data.dart'; // Import dummy data
import 'package:sukkanama/widgets/establishment_card.dart'; // Import EstablishmentCard widget
import 'package:sukkanama/screens/rooms/search_results_screen.dart'; // Import SearchType

class DaySearchResultScreen extends StatefulWidget {
  final String selectedLocation;
  final DateTime checkInDate;
  final int numberOfDays;

  const DaySearchResultScreen({
    super.key,
    required this.selectedLocation,
    required this.checkInDate,
    required this.numberOfDays,
  });

  @override
  State<DaySearchResultScreen> createState() => _DaySearchResultScreenState();
}

class _DaySearchResultScreenState extends State<DaySearchResultScreen> {
  late DateTime _currentCheckInDate;
  late int _currentNumberOfDays;
  late String _currentDisplayLocation;

  @override
  void initState() {
    super.initState();
    _currentCheckInDate = widget.checkInDate;
    _currentNumberOfDays = widget.numberOfDays;
    _currentDisplayLocation = widget.selectedLocation;
  }

  void _changeDate(int days) {
    setState(() {
      _currentCheckInDate = _currentCheckInDate.add(Duration(days: days));
    });
  }

  void _changeLocation() {
    debugPrint('Change Location tapped');
  }

  void _editNumberOfDays() {
    debugPrint('Edit Number of Days tapped');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day Room Results'),
      ),
      body: Column(
        children: [
          // Date, Location, and Number of Days Display
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_left),
                      onPressed: () => _changeDate(-1),
                    ),
                    Column(
                      children: [
                        Text(
                          DateFormat('MMM').format(_currentCheckInDate),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            DateFormat('dd').format(_currentCheckInDate),
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_right),
                      onPressed: () => _changeDate(1),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentDisplayLocation,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: _changeLocation,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'For $_currentNumberOfDays day${_currentNumberOfDays > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: _editNumberOfDays,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List of Establishment Cards
          Expanded(
            child: ListView.builder(
              itemCount: dummyEstablishments.length,
              itemBuilder: (context, index) {
                final establishment = dummyEstablishments[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/establishment_detail',
                      arguments: {
                        'establishmentId': establishment.id,
                        'searchType': SearchType.day,
                        'selectedDate': _currentCheckInDate,
                        'numberOfDays': _currentNumberOfDays,
                      },
                    );
                  },
                  child: EstablishmentCard(
                    establishment: establishment,
                  ),
                );
              },
            ),
          ),
          // Filters (Vertical Scroll) - This section remains as is for now, as the request focuses on the establishment card.
          Container(
            height: 100, // Fixed height for filters section
            color: Colors.grey[100],
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filters (Facilities)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal, // Make it horizontally scrollable
                    itemCount: 5, // Placeholder for 5 filters
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Chip(
                          label: Text('Facility ${index + 1}'),
                          onDeleted: () {
                            debugPrint('Filter ${index + 1} removed');
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement navigation to a search or filter screen
          debugPrint('Floating Action Button Pressed');
        },
        child: const Icon(Icons.filter_list),
      ),
    );
  }
}