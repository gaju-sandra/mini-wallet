import 'package:flutter/material.dart';

// Holds the four pages and the menu at the bottom
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;

  // We will replace these with the real pages
  final pages = const [
    Center(child: Text('Home page')),
    Center(child: Text('Accounts page')),
    Center(child: Text('Send page')),
    Center(child: Text('Activity page')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Accounts'),
          NavigationDestination(icon: Icon(Icons.send_outlined), label: 'Send'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Activity'),
        ],
      ),
    );
  }
}