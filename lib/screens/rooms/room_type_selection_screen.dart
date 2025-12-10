import 'package:flutter/material.dart';
import 'hourly_charge_search_screen.dart';
import 'day_charge_search_screen.dart';

class RoomTypeSelectionScreen extends StatelessWidget {
  static const String routeName = '/room_type_selection';

  const RoomTypeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Booking Type'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBookingTypeButton(
              context: context,
              title: 'Hourly Charge Rooms',
              icon: Icons.timer,
              onTap: () {
                Navigator.pushNamed(context, HourlyChargeSearchScreen.routeName);
              },
            ),
            const SizedBox(height: 20),
            _buildBookingTypeButton(
              context: context,
              title: 'Day Charge Rooms',
              icon: Icons.calendar_today,
              onTap: () {
                Navigator.pushNamed(context, DayChargeSearchScreen.routeName);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingTypeButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7,
      height: 120,
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: Theme.of(context).primaryColor),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
