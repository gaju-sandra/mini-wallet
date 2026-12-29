import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/api.dart';
import 'package:frontend/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Answers like the real API, so the tests do not need the server
http.Client fakeApi() {
  return MockClient((request) async {
    if (request.method == 'POST') {
      final amount = jsonDecode(request.body)['amount'];
      return amount > 100000
          ? http.Response(jsonEncode({'error': 'Insufficient balance'}), 400)
          : http.Response('{}', 201);
    }
    if (request.url.path == '/accounts') {
      return http.Response(
        jsonEncode([
          {'id': '1000123401', 'name': 'Aline Uwase', 'balance': 250000},
          {'id': '1000123402', 'name': 'Jean Bosco Habimana', 'balance': 15000},
        ]),
        200,
      );
    }
    return http.Response(
      jsonEncode([
        {'from': '1000123401', 'to': '1000123402', 'amount': 20000, 'fee': 200, 'reason': null},
      ]),
      200,
    );
  });
}

// Opens the app on a phone-sized screen and presses Start
Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MiniWalletApp());
  await tester.tap(find.text('Start'));
  await tester.pumpAndSettle();
}

// Opens the Send page and fills the form
Future<void> fillForm(WidgetTester tester, String to, String amount) async {
  await tester.tap(find.byIcon(Icons.send_outlined));
  await tester.pumpAndSettle();
   // Jean Bosco is in the list. Any other number is typed.
  final inList = to == '1000123402';
  await tester.tap(find.byKey(const Key('receiver')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(inList ? 'Jean Bosco Habimana' : 'Other account number').last);
  await tester.pumpAndSettle();
  if (!inList) await tester.enterText(find.byKey(const Key('to')), to);
  await tester.enterText(find.byKey(const Key('amount')), amount);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows the totals from the API', (tester) async {
    client = fakeApi();
    await openApp(tester);
    expect(find.text('265,000 RWF'), findsOneWidget);
    expect(find.text('200 RWF'), findsOneWidget);
  });

  testWidgets('accounts can be searched', (tester) async {
    client = fakeApi();
    await openApp(tester);
    await tester.tap(find.byIcon(Icons.people_outline).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'aline');
    await tester.pumpAndSettle();
    expect(find.text('Aline Uwase'), findsOneWidget);
    expect(find.text('Jean Bosco Habimana'), findsNothing);
  });

  testWidgets('shows a message when the server is off, then recovers', (tester) async {
    client = MockClient((request) async => throw http.ClientException('off'));
    await openApp(tester);
    expect(find.text('Could not reach the server'), findsOneWidget);

    client = fakeApi();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Total balance'), findsOneWidget);
  });

  testWidgets('sends money and shows it in activity', (tester) async {
    client = fakeApi();
    await openApp(tester);
    await fillForm(tester, '1000123402', '20000');
    expect(find.text('20,200 RWF'), findsOneWidget);
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and send'));
    await tester.pumpAndSettle();
    expect(find.text('Money sent'), findsOneWidget);
    await tester.tap(find.text('View activity'));
    await tester.pumpAndSettle();
    expect(find.text('Aline Uwase to Jean Bosco Habimana'), findsOneWidget);
  });

  testWidgets('shows why the server rejected a transfer', (tester) async {
    client = fakeApi();
    await openApp(tester);
    await fillForm(tester, '1000123402', '900000');
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm and send'));
    await tester.pumpAndSettle();
    expect(find.text('Insufficient balance'), findsOneWidget);
  });

  testWidgets('the form checks the fields before review', (tester) async {
    client = fakeApi();
    await openApp(tester);
    await fillForm(tester, '1000123401', '0');
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Sender and receiver are the same account'), findsOneWidget);
    expect(find.text('Amount must be greater than zero'), findsOneWidget);
  });
}