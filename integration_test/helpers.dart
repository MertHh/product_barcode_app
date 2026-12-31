import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Barcode, name, category, unit price, tax rate, stock.
const testProducts = [
  ['TEST-1', 'Test Milk', 'Dairy', '32.5', '1', '40'],
  ['TEST-2', 'Test Bread', 'Bakery', '15', '1', ''],
  ['TEST-3', 'Test Tea', 'Drinks', '89,90', '10', '12'],
];

/// Gives the real database time to answer, then waits for animations.
Future<void> settle(WidgetTester tester, {int seconds = 1}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}

/// Taps the field first, as a user would: enterText alone does not give the
/// focus back to a field that has lost it.
Future<void> enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  // On a phone the keyboard slides in and moves the page.
  await settle(tester);
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> search(WidgetTester tester, String barcode) async {
  await enter(tester, 'search', barcode);
  await press(tester, find.text('Search'));
}

/// Saves the form and waits until the message at the bottom is gone.
Future<void> save(WidgetTester tester) async {
  await press(tester, find.text('Save'));
  await settle(tester, seconds: 5);
}
