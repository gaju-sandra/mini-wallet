import 'package:flutter/material.dart';

import '../services/api.dart';
import '../models/models.dart';
import '../core/theme.dart';
import '../widgets/widgets.dart';

// Shows the transfer before sending it, then shows the result
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.accounts,
    required this.fromId,
    required this.toId,
    required this.amount,
  });
  final List<Account> accounts;
  final String fromId;
  final String toId;
  final int amount;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  bool sending = false;
  bool done = false;
  String? problem; // why it was rejected, or null if it worked

  Future<void> send() async {
    setState(() => sending = true);
    String? answer;
    try {
      answer = await sendTransfer(widget.fromId, widget.toId, widget.amount);
    } catch (error) {
      debugPrint('Could not send: $error');
      answer = 'No answer from the server. Check Activity before you try again';
    }
    if (!mounted) return;
    setState(() {
      sending = false;
      done = true;
      problem = answer;
    });
  }

  // Finds the name, or shows the number if the account is unknown
  String nameOf(String id) {
    for (final account in widget.accounts) {
      if (account.id == id) return account.name;
    }
    return id;
  }

  @override
  Widget build(BuildContext context) {
    final fee = calculateFee(widget.amount);
    final worked = done && problem == null;

    return PopScope(
      canPop: !sending && !done,
      // After sending, Back also leaves this page as finished
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && done) Navigator.of(context).pop(true);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(done ? 'Result' : 'Review transfer')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (done) ...[
              Icon(
                worked ? Icons.check_circle : Icons.cancel,
                size: 64,
                color: worked ? green : red,
              ),
              const SizedBox(height: 12),
              Text(
                worked ? 'Money sent' : 'Transfer not completed',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              if (problem != null) Text(problem!, textAlign: TextAlign.center),
              const SizedBox(height: 20),
            ],
            InfoRow('From', nameOf(widget.fromId)),
            InfoRow('To', nameOf(widget.toId)),
            InfoRow('Amount', rwf(widget.amount)),
            InfoRow('Fee', rwf(fee)),
            InfoRow('Total to pay', rwf(widget.amount + fee)),
            const SizedBox(height: 24),
            if (done)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('View activity'),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                // null turns the button off, so nobody can send twice
                onPressed: sending ? null : send,
                child: Text(sending ? 'Sending...' : 'Confirm and send'),
              ),
          ],
        ),
      ),
    );
  }
}