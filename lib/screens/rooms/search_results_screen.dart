import 'package:sukkanama/widgets/establishment_card.dart';
import 'package:flutter/material.dart';
import 'package:sukkanama/core/models/establishment.dart';
import 'package:sukkanama/core/services/establishment_service.dart';
import 'package:intl/intl.dart';
import 'establishment_detail_screen.dart';

enum SearchType { hourly, day }

extension SearchTypeExtension on SearchType {
  String toShortString() {
    return toString().split('.').last;
  }
}

class SearchResultsScreen extends StatefulWidget {
  static const String routeName = '/search_results';

  final SearchType searchType;
  final String selectedLocation;
  final DateTime selectedDate;
  final int? numberOfDays; // Only for day search

  const SearchResultsScreen({
    super.key,
    required this.searchType,
    required this.selectedLocation,
    required this.selectedDate,
    this.numberOfDays,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late DateTime _currentDisplayDate;
  late String _currentDisplayLocation;
  late int _currentNumberOfDays;
  final EstablishmentService _establishmentService = EstablishmentService();
  Stream<List<Establishment>>? _establishmentsStream;

  @override
  void initState() {
    super.initState();
    _currentDisplayDate = widget.selectedDate;
    _currentDisplayLocation = widget.selectedLocation;
    _currentNumberOfDays = widget.numberOfDays ?? 1;
    _fetchEstablishments();
  }

  void _fetchEstablishments() {
    setState(() {
      _establishmentsStream = _establishmentService.searchEstablishments(
        location: _currentDisplayLocation,
        date: _currentDisplayDate,
        searchType: widget.searchType,
        numberOfDays: _currentNumberOfDays,
      );
    });
  }

  void _changeDate(int days) {
    setState(() {
      _currentDisplayDate = _currentDisplayDate.add(Duration(days: days));
      _fetchEstablishments(); // Re-fetch search results for the new date
    });
  }

  void _changeNumberOfDays(int days) {
    if ((_currentNumberOfDays + days) >= 1 &&
        (_currentNumberOfDays + days) <= 5) {
      setState(() {
        _currentNumberOfDays += days;
        _fetchEstablishments(); // Re-fetch search results for the new number of days
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            '${widget.searchType == SearchType.hourly ? "Hourly" : "Day"} Room Results'),
      ),
      body: Column(
        children: [
          // Build the top filter/control card
          _buildControlsCard(context),
          // List of Establishment Cards
          Expanded(
            child: StreamBuilder<List<Establishment>>(
              stream: _establishmentsStream,
              builder: (context, snapshot) {
                debugPrint(snapshot.toString()); // Changed from print to debugPrint
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text('No establishments found for the selected criteria.'));
                }

                final establishments = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: establishments.length,
                  itemBuilder: (context, index) {
                    final establishment = establishments[index];
                    return _buildEstablishmentCard(establishment);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstablishmentCard(Establishment establishment) {
    return GestureDetector(
      onTap: () {
        // Navigate to Establishment Detail Screen
        Navigator.pushNamed(
          context,
          EstablishmentDetailScreen.routeName,
          arguments: {
            'establishmentId': establishment.id,
            'selectedDate': _currentDisplayDate,
            'searchType': widget.searchType,
            'numberOfDays': _currentNumberOfDays,
          },
        );
      },
      child: EstablishmentCard(
        establishment: establishment,
      ),
    );
  }

  Widget _buildControlsCard(BuildContext context) {
    return Card(
      elevation: 8,
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color:
          Theme.of(context).colorScheme.primary, // Using primary color for the card
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Location on the left
            Expanded(
              flex: 2,
              child: Text(
                _currentDisplayLocation,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            // Day changer in the middle
            Row(
              mainAxisSize: MainAxisSize.min, // Keep arrows close
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_left, color: Colors.white),
                  onPressed: () => _changeDate(-1),
                ),
                Column(
                  children: [
                    Text(
                      DateFormat('MMM').format(_currentDisplayDate),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.white70),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        DateFormat('dd').format(_currentDisplayDate),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_right, color: Colors.white),
                  onPressed: () => _changeDate(1),
                ),
              ],
            ),

            // Number of days changer on the right
            if (widget.searchType == SearchType.day)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove,
                        size: 18, color: Colors.white70),
                    onPressed: () => _changeNumberOfDays(-1),
                  ),
                  Text('$_currentNumberOfDays',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.white)),
                  IconButton(
                    icon:
                        const Icon(Icons.add, size: 18, color: Colors.white70),
                    onPressed: () => _changeNumberOfDays(1),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}