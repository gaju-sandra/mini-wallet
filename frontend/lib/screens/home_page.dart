import 'package:flutter/material.dart';

import '../models/models.dart';
import '../core/theme.dart';
import '../widgets/widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.accounts,
    required this.transfers,
    required this.openAccounts,
    required this.openActivity,
    required this.sendFrom,
  });
  final List<Account> accounts;
  final List<Transfer> transfers;
  final VoidCallback openAccounts;
  final VoidCallback openActivity;
  final void Function(String accountId) sendFrom;

  @override
  Widget build(BuildContext context) {
    final totalBalance = accounts.fold(0, (sum, account) => sum + account.balance);
    final totalFees = transfers.fold(0, (sum, transfer) => sum + transfer.fee);
    final sent = transfers.where((transfer) => transfer.worked).length;
    final rejected = transfers.length - sent;
    const amountStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.bold);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageTitle('Home'),
        Row(
          children: [
            InfoBox(
              label: 'Total balance',
              icon: Icons.account_balance_wallet_outlined,
              onTap: openAccounts,
              child: Text(rwf(totalBalance), style: amountStyle),
            ),
            const SizedBox(width: 12),
            InfoBox(
              label: 'Accounts',
              icon: Icons.people_outline,
              count: accounts.length,
              onTap: openAccounts,
              child: Row(
                spacing: 4,
                children: [
                  for (final account in accounts.take(4)) InitialsCircle(account.name, size: 28),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            InfoBox(
              label: 'Transfers',
              icon: Icons.swap_horiz,
              count: transfers.length,
              onTap: openActivity,
              child: Row(
                spacing: 6,
                children: [
                  CountCircle(sent, color: Colors.white, textColor: green),
                  const Text('sent'),
                  CountCircle(rejected, color: red, textColor: Colors.white),
                  const Text('rejected'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            InfoBox(
              label: 'Fees collected',
              icon: Icons.percent,
              onTap: openActivity,
              child: Text(rwf(totalFees), style: amountStyle),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(
              child: Text('Accounts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            TextButton(onPressed: openAccounts, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        // The row of people. Swipe sideways to see everyone.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final account in accounts)
                InkWell(
                  onTap: () => sendFrom(account.id),
                  child: SizedBox(
                    width: 88,
                    child: Column(
                      children: [
                        InitialsCircle(account.name, size: 58),
                        const SizedBox(height: 8),
                        Text(
                          account.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.savings_outlined, color: green),
          title: Text('Free up to 10,000 RWF'),
          subtitle: Text('Above that, the sender pays a 1% fee.'),
        ),
      ],
    );
  }
}
