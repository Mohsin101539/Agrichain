// This is a basic Flutter widget test for AgriChain.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:agrichain/app.dart';

void main() {
  testWidgets('App splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: AgriChainApp(),
      ),
    );

    // Verify that splash screen title is present
    expect(find.text('AgriChain'), findsOneWidget);

    // Complete the splash screen timer and let navigation settle
    await tester.pump(const Duration(milliseconds: 3500));
    await tester.pumpAndSettle();
  });
}
