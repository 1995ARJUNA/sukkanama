import 'package:flutter/material.dart';
import 'package:sukkanama/core/services/establishment_service.dart';
import 'search_results_screen.dart';

class DayChargeSearchScreen extends StatefulWidget {
  static const String routeName = '/day_charge_search';

  const DayChargeSearchScreen({super.key});

  @override
  State<DayChargeSearchScreen> createState() => _DayChargeSearchScreenState();
}

class _DayChargeSearchScreenState extends State<DayChargeSearchScreen> {
  final TextEditingController _locationController = TextEditingController();
  DateTime _selectedCheckInDate = DateTime.now();
  int _numberOfDays = 1;
  DateTime get _selectedCheckOutDate =>
      _selectedCheckInDate.add(Duration(days: _numberOfDays));

  List<String> _districts = [];
  String? _selectedDistrict;
  List<String> _towns = [];
  bool _isLoadingDistricts = true;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _selectedCheckInDate =
        DateTime.now().add(const Duration(days: 1)); // Set initial date to tomorrow
    _loadDistricts();
  }

  Future<void> _loadDistricts() async {
    setState(() {
      _isLoadingDistricts = true;
    });
    final districts = await EstablishmentService().getDistricts();
    setState(() {
      _districts = districts;
      _isLoadingDistricts = false;
    });
  }

  Future<void> _loadTowns(String district) async {
    final towns = await EstablishmentService().getNearestTowns(district);
    setState(() {
      _towns = towns;
    });
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectCheckInDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedCheckInDate,
      firstDate:
          DateTime.now().add(const Duration(days: 1)), // Cannot select today
      lastDate:
          DateTime.now().add(const Duration(days: 30)), // Max 30 days ahead
    );
    if (picked != null && picked != _selectedCheckInDate) {
      setState(() {
        _selectedCheckInDate = picked;
      });
    }
  }

  void _searchRooms() {
    if (_formKey.currentState!.validate()) {
      final location = _locationController.text.trim();
      if (_towns.isNotEmpty &&
          !_towns.any((town) => town.toLowerCase() == location.toLowerCase())) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This town does not have any rooms.')),
        );
        return;
      }
      // Navigate to the day search result screen
      Navigator.pushNamed(
        context,
        SearchResultsScreen.routeName,
        arguments: {
          'searchType': SearchType.day,
          'selectedLocation': location,
          'selectedDate': _selectedCheckInDate,
          'numberOfDays': _numberOfDays,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Day Charge Rooms'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoadingDistricts)
                const Center(child: CircularProgressIndicator())
              else
                DropdownButtonFormField<String>(
                  value: _selectedDistrict,
                  decoration: const InputDecoration(
                    labelText: 'District',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_city),
                  ),
                  items: _districts.map((String district) {
                    return DropdownMenuItem<String>(
                      value: district,
                      child: Text(district),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedDistrict = newValue;
                      _locationController.clear();
                      _towns = [];
                      if (newValue != null) {
                        _loadTowns(newValue);
                      }
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Please select a district' : null,
                ),
              const SizedBox(height: 20),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  // Sync the controller text here
                  _locationController.text = textEditingValue.text;
                  if (textEditingValue.text == '') {
                    return const Iterable<String>.empty();
                  }
                  return _towns.where((String option) {
                    return option
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase());
                  });
                },
                onSelected: (String selection) {
                  _locationController.text = selection;
                },
                fieldViewBuilder: (BuildContext context,
                    TextEditingController fieldController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted) {
                  return TextFormField(
                    controller: fieldController,
                    focusNode: focusNode,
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
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                'You can select check-in date 30 days ahead from tomorrow onward.',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 10), // Add some spacing
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => _selectCheckInDate(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 20),
                            const SizedBox(width: 16),
                            Text(
                              'Check-in Date: ${_selectedCheckInDate.day}/${_selectedCheckInDate.month}/${_selectedCheckInDate.year}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const Spacer(),
                            const Icon(Icons.edit, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          const Icon(Icons.hotel, size: 20),
                          const SizedBox(width: 16),
                          const Text('Number of Days:', style: TextStyle(fontSize: 16)),
                          Expanded(
                            child: Slider(
                              value: _numberOfDays.toDouble(),
                              min: 1,
                              max: 5,
                              divisions: 4,
                              label: _numberOfDays.toString(),
                              onChanged: (double value) {
                                setState(() {
                                  _numberOfDays = value.round();
                                });
                              },
                            ),
                          ),
                          Text('$_numberOfDays', style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 20),
                          const SizedBox(width: 16),
                          Text(
                            'Check-out Date: ${_selectedCheckOutDate.day}/${_selectedCheckOutDate.month}/${_selectedCheckOutDate.year}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
      ),
    );
  }
}