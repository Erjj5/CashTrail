// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:cash_trail/features/settings/currency_controller.dart';
import 'package:cash_trail/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CashTrail home renders', (tester) async {
    await initializeDateFormatting('en_PH');
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const CashTrailApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CashTrail'), findsOneWidget);
    expect(find.text('No transactions for this month'), findsOneWidget);
  });
}
