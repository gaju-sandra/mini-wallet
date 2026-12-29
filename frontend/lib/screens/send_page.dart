import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import 'review_page.dart';
import '../widgets/widgets.dart';

// The last choice in the receiver list. It opens a box to type a number.
const otherAccount = 'other';

class SendPage extends StatefulWidget {
  const SendPage({super.key, required this.accounts, required this.fromId, required this.onDone});
  final List<Account> accounts;
  final String fromId;
  final VoidCallback onDone;

  @override
  State<SendPage> createState() => _SendPageState();
}

class _SendPageState extends State<SendPage> {
  final formKey = GlobalKey<FormState>();
  final toController = TextEditingController();
  final amountController = TextEditingController();
  late String fromId = widget.fromId;
  String? receiver; // an account number, or otherAccount

  @override
  void dispose() {
    toController.dispose();
    amountController.dispose();
    super.dispose();
  }

  String? checkReceiver(String? text) {
    final id = (text ?? '').trim();
    if (id.isEmpty) return 'Enter an account number';
    if (id == fromId) return 'Sender and receiver are the same account';
    return null;
  }

  String? checkAmount(String? text) {
    if ((text ?? '').isEmpty) return 'Enter an amount';
    final amount = int.tryParse(text!);
    if (amount == null) return 'This amount is too big';
    if (amount <= 0) return 'Amount must be greater than zero';
    return null;
  }

  void changeSender(String? id) {
    setState(() {
      fromId = id!;
      // The sender cannot also be the receiver
      if (receiver == fromId) receiver = null;
    });
  }

  Future<void> review() async {
    // Stops here and shows the errors if a field is wrong
    if (!formKey.currentState!.validate()) return;

    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => ReviewPage(
          accounts: widget.accounts,
          fromId: fromId,
          toId: receiver == otherAccount ? toController.text.trim() : receiver!,
          amount: int.parse(amountController.text),
        ),
      ),
    );
    if (finished == true) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final sender = widget.accounts.firstWhere((account) => account.id == fromId);
    final amount = int.tryParse(amountController.text) ?? 0;
    final fee = calculateFee(amount);

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageTitle('Send money'),
          DropdownButtonFormField<String>(
            initialValue: fromId,
            isExpanded: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: 'From',
              helperText: 'Available: ${rwf(sender.balance)}',
            ),
            items: [
              for (final account in widget.accounts)
                DropdownMenuItem(value: account.id, child: Text(account.name)),
            ],
            onChanged: changeSender,
          ),
          const SizedBox(height: 16),
          // A new key makes a new list when the sender changes
          KeyedSubtree(
            key: ValueKey(fromId),
            child: DropdownButtonFormField<String>(
              key: const Key('receiver'),
              initialValue: receiver,
              isExpanded: true,
              validator: (id) => id == null ? 'Choose who receives the money' : null,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'To'),
              items: [
                for (final account in widget.accounts)
                  if (account.id != fromId)
                    DropdownMenuItem(value: account.id, child: Text(account.name)),
                const DropdownMenuItem(value: otherAccount, child: Text('Other account number')),
              ],
              onChanged: (id) => setState(() => receiver = id),
            ),
          ),
          if (receiver == otherAccount) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('to'),
              controller: toController,
              validator: checkReceiver,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Account number',
                hintText: '1000123499',
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('amount'),
            controller: amountController,
            validator: checkAmount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            // Redraws the page so the fee changes while typing
            onChanged: (text) => setState(() {}),
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Amount (RWF)',
              hintText: '20000',
            ),
          ),
          const SizedBox(height: 16),
          InfoRow('Fee', rwf(fee)),
          InfoRow('Total to pay', rwf(amount + fee)),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: review,
            child: const Text('Review transfer'),
          ),
        ],
      ),
    );
  }
}