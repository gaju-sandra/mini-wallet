import 'package:flutter/material.dart';

import '../models/models.dart';
import '../core/theme.dart';
import '../widgets/widgets.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.accounts, required this.transfers});
  final List<Account> accounts;
  final List<Transfer> transfers;

  @override
  Widget build(BuildContext context) {
    final names = {for (final account in accounts) account.id: account.name};

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageTitle('Activity'),
        if (transfers.isEmpty) const Text('No transfers yet. Send money to see it here.'),
        for (final transfer in transfers)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              transfer.worked ? Icons.check_circle : Icons.cancel,
              color: transfer.worked ? green : red,
            ),
            title: Text(
              '${names[transfer.from] ?? transfer.from} to ${names[transfer.to] ?? transfer.to}',
            ),
            subtitle: Text(
              '${rwf(transfer.amount)}\n${transfer.reason ?? 'Sent. Fee: ${rwf(transfer.fee)}'}',
            ),
          ),
      ],
    );
  }
}