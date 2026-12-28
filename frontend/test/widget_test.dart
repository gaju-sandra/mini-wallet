import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Start opens the home page and the menu changes pages', (tester) async {
    await tester.pumpWidget(const MiniWalletApp());

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);

    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts page'), findsOneWidget);
  });
}