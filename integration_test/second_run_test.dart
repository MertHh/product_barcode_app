import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_barcode_app/main.dart' as app;

import 'helpers.dart';

/// Checks that the products of first_run_test.dart survived a restart,
/// then edits and deletes them.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('products persist and can be edited and deleted', (tester) async {
    await app.main();
    await settle(tester, seconds: 3);

    for (final [barcode, name, ...] in testProducts) {
      await search(tester, barcode);
      expect(find.text(name), findsOneWidget);

      await press(tester, find.text('Edit'));
      await enter(tester, 'stock', '7');
      await save(tester);
      expect(find.text('Stock: 7'), findsOneWidget);

      await press(tester, find.text('Delete'));
      await press(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await settle(tester, seconds: 5);

      await search(tester, barcode);
      expect(find.text('Product not found'), findsOneWidget);
      await press(tester, find.text('No'));
    }
  });
}
