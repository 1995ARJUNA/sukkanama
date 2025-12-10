import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:sukkanama/providers/auth_provider.dart'; // Import AuthProvider
import 'package:sukkanama/screens/main/home_tab_screen.dart';
import 'package:sukkanama/screens/bookings/my_bookings_screen.dart';
import 'package:sukkanama/screens/main/my_profile_screen.dart';
import 'package:sukkanama/screens/main/my_wallet_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeTabScreen(),
    MyBookingsScreen(),
    MyWalletScreen(),
    MyProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isOwner = authProvider.isOwner;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome Back...!'),
        actions: [
          // Only show Admin Button if user is owner
          if (isOwner) ...[
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Manage Banners',
              onPressed: () {
                Navigator.pushNamed(context, '/admin_banners');
              },
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month), // Or another suitable icon
              tooltip: 'Pending Bookings',
              onPressed: () {
                Navigator.pushNamed(context, '/pending_bookings');
              },
            ),
          ],
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authProvider.signOut();
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_online),
            label: 'My Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'My Wallet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'My Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
