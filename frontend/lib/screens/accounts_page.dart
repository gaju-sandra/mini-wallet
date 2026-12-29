import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/widgets.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key, required this.accounts, required this.sendFrom});
  final List<Account> accounts;
  final void Function(String accountId) sendFrom;

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final words = search.trim().toLowerCase();
    final found = widget.accounts.where((account) {
      return account.name.toLowerCase().contains(words) || account.id.contains(words);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageTitle('Accounts'),
        TextField(
          onChanged: (text) => setState(() => search = text),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
            hintText: 'Search by name or number',
          ),
        ),
        const SizedBox(height: 8),
        if (found.isEmpty)
          const Padding(padding: EdgeInsets.all(20), child: Text('No account found')),
        for (final account in found)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: InitialsCircle(account.name),
            title: Text(account.name),
            subtitle: Text('${account.id}\n${rwf(account.balance)}'),
            trailing: OutlinedButton(
              onPressed: () => widget.sendFrom(account.id),
              child: const Text('Send'),
            ),
          ),
      ],
    );
  }
}