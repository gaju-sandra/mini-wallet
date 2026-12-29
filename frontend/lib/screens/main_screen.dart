import 'package:flutter/material.dart';

import 'accounts_page.dart';
import 'activity_page.dart';
import '../services/api.dart';
import 'home_page.dart';
import '../models/models.dart';
import 'send_page.dart';
// Loads the data, and holds the four pages and the menu at the bottom
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  String? fromId; // the account chosen to send money from
  List<Account> accounts = [];
  List<Transfer> transfers = [];
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  // Gets the newest data from the API
  Future<void> load() async {
    try {
      final newAccounts = await fetchAccounts();
      final newTransfers = await fetchTransfers();
      if (!mounted) return;
      setState(() {
        accounts = newAccounts;
        transfers = newTransfers;
        loading = false;
        failed = false;
      });
    } catch (error) {
      debugPrint('Could not load: $error');
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  void openTab(int index) => setState(() => tab = index);

  void sendFrom(String accountId) {
    setState(() {
      fromId = accountId;
      tab = 2;
    });
  }

  Widget buildPage() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not reach the server'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                setState(() => loading = true);
                load();
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    return switch (tab) {
      0 => HomePage(
          accounts: accounts,
          transfers: transfers,
          openAccounts: () => openTab(1),
          openActivity: () => openTab(3),
          sendFrom: sendFrom,
        ),
      1 => AccountsPage(accounts: accounts, sendFrom: sendFrom),
           2 => SendPage(
          accounts: accounts,
          fromId: fromId ?? accounts.first.id,
          onDone: () {
            openTab(3);
            load(); // shows the new balances
          },
        ),
      _ => ActivityPage(accounts: accounts, transfers: transfers),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Pull down to load the newest data
        child: RefreshIndicator(onRefresh: load, child: buildPage()),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: openTab,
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