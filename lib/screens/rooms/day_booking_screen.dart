import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sukkanama/core/services/location_service.dart';
import 'package:sukkanama/screens/rooms/day_search_result_screen.dart';

class DayBookingScreen extends StatefulWidget {
  const DayBookingScreen({super.key});

  @override
  State<DayBookingScreen> createState() => _DayBookingScreenState();
}

class _DayBookingScreenState extends State<DayBookingScreen> {
  final LocationService _locationService = LocationService();

  String? _selectedDistrict;
  String? _selectedCity;
  int _elderCount = 1;
  int _childCount = 0;
  List<int> _childrenAges = [];
  DateTime _checkInDate = DateTime.now();
  int _numberOfDays = 1;

  List<String> _districts = [];
  List<String> _cities = [];
  bool _isLoadingDistricts = true;
  bool _isLoadingCities = false;

  List<TextEditingController> _ageControllers = [];

  @override
  void initState() {
    super.initState();
    _loadDistricts();
  }

  Future<void> _loadDistricts() async {
    setState(() => _isLoadingDistricts = true);
    try {
      _locationService.getDistricts().listen((districts) {
        setState(() {
          _districts = districts;
          _isLoadingDistricts = false;
        });
      });
    } catch (e) {
      setState(() => _isLoadingDistricts = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading districts: $e')));
    }
  }

  Future<void> _loadCities(String district) async {
    if (district.isEmpty) return;

    setState(() => _isLoadingCities = true);
    try {
      _locationService.getCitiesForDistrict(district).listen((cities) {
        setState(() {
          _cities = cities;
          _isLoadingCities = false;
          _selectedCity = cities.isNotEmpty ? cities.first : null;
        });
      });
    } catch (e) {
      setState(() => _isLoadingCities = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading cities: $e')));
    }
  }

  void _updateChildrenAges() {
    setState(() {
      if (_childrenAges.length > _childCount) {
        _childrenAges = _childrenAges.sublist(0, _childCount);
        _ageControllers = _ageControllers.sublist(0, _childCount);
      } else if (_childrenAges.length < _childCount) {
        while (_childrenAges.length < _childCount) {
          _childrenAges.add(0);
          _ageControllers.add(TextEditingController());
        }
      }
    });
  }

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

  DateTime _getCheckoutDate() {
    return _checkInDate.add(Duration(days: _numberOfDays));
  }

  bool _validateForm() {
    if (_selectedDistrict == null || _selectedDistrict!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a district')));
      return false;
    }

    if (_selectedCity == null || _selectedCity!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a city/town')),
      );
      return false;
    }

    if (_elderCount < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least 1 elder')),
      );
      return false;
    }

    // Validate children ages
    for (int i = 0; i < _childCount; i++) {
      if (_childrenAges[i] < 0 || _childrenAges[i] > 12) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Children ages must be between 0 and 12'),
          ),
        );
        return false;
      }
    }

    return true;
  }

  void _searchRooms() {
    if (!_validateForm()) return;

    // Navigate to DaySearchResultScreen with enhanced parameters
    Navigator.pushNamed(
      context,
      '/day_search_result',
      arguments: {
        'district': _selectedDistrict,
        'nearestCity': _selectedCity,
        'elderCount': _elderCount,
        'childCount': _childCount,
        'childrenAges': _childrenAges,
        'checkInDate': _checkInDate,
        'numberOfDays': _numberOfDays,
        'checkoutDate': _getCheckoutDate(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Day Charge Room')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Location Selection Section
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
                    Text(
                      'Location',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),

                    // District Selection
                    _buildDropdownField(
                      label: 'Select District',
                      value: _selectedDistrict,
                      items: _districts,
                      isLoading: _isLoadingDistricts,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedDistrict = newValue;
                          _selectedCity = null;
                          _cities.clear();
                        });
                        if (newValue != null) {
                          _loadCities(newValue);
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // City Selection
                    _buildDropdownField(
                      label: 'Select Nearest City/Town',
                      value: _selectedCity,
                      items: _cities,
                      isLoading: _isLoadingCities,
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCity = newValue;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Guest Information Section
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
                    Text(
                      'Guest Information',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),

                    // Elder Count
                    _buildCounterField(
                      label: 'Number of Elders',
                      value: _elderCount,
                      min: 1,
                      max: 10,
                      onChanged: (int newValue) {
                        setState(() {
                          _elderCount = newValue;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Child Count
                    _buildCounterField(
                      label: 'Number of Children (0-12 years)',
                      value: _childCount,
                      min: 0,
                      max: 10,
                      onChanged: (int newValue) {
                        setState(() {
                          _childCount = newValue;
                        });
                        _updateChildrenAges();
                      },
                    ),

                    // Children Ages
                    if (_childCount > 0) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Children Ages',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(
                        _childCount,
                        (index) => _buildAgeField(index),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Date and Duration Section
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
                    Text(
                      'Booking Details',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),

                    // Check-in Date
                    _buildDateField(
                      label: 'Check-in Date',
                      date: _checkInDate,
                      onTap: () => _selectCheckInDate(context),
                    ),

                    const SizedBox(height: 16),

                    // Number of Days
                    _buildCounterField(
                      label: 'Number of Days (1-5)',
                      value: _numberOfDays,
                      min: 1,
                      max: 5,
                      onChanged: (int newValue) {
                        setState(() {
                          _numberOfDays = newValue;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Checkout Date (Auto-calculated)
                    _buildDateField(
                      label: 'Check-out Date (Auto-calculated)',
                      date: _getCheckoutDate(),
                      onTap: null, // Disabled since it's auto-calculated
                      isReadOnly: true,
                    ),
                  ],
                ),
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
                'Search Available Rooms',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required bool isLoading,
    required void Function(String? newValue) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        InputDecorator(
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            suffixIcon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_drop_down),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: Text(
                'Select $label',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              value: value,
              onChanged: isLoading ? null : onChanged,
              items: items.map<DropdownMenuItem<String>>((String item) {
                return DropdownMenuItem<String>(value: item, child: Text(item));
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterField({
    required String label,
    required int value,
    required int min,
    required int max,
    required void Function(int newValue) onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
        ),
        const SizedBox(width: 16),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: value > min ? () => onChanged(value - 1) : null,
              disabledColor: Colors.grey,
            ),
            Container(
              width: 60,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: value < max ? () => onChanged(value + 1) : null,
              disabledColor: Colors.grey,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAgeField(int index) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Child ${index + 1} Age',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 100,
          child: TextField(
            controller: _ageControllers[index],
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              hintText: 'Age',
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                setState(() {
                  _childrenAges[index] = int.tryParse(value) ?? 0;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime date,
    required void Function()? onTap,
    bool isReadOnly = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: isReadOnly
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: onTap,
                        ),
                ),
                child: Text(
                  DateFormat('EEEE, MMM d, yyyy').format(date),
                  style: TextStyle(
                    fontSize: 16,
                    color: isReadOnly ? Colors.grey[600] : Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
