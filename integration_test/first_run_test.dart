import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:product_barcode_app/main.dart' as app;

import 'helpers.dart';

/// Adds products to the real database. Run second_run_test.dart afterwards.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adds products through the not found dialog', (tester) async {
    await app.main();
    await settle(tester, seconds: 3);

    for (final [barcode, name, category, price, tax, stock] in testProducts) {
      await search(tester, barcode);
      expect(
        find.text('Product not found. Would you like to add a new product?'),
        findsOneWidget,
      );
      await press(tester, find.text('Yes'));
      await enter(tester, 'name', name);
      await enter(tester, 'category', category);
      await enter(tester, 'unitPrice', price);
      await enter(tester, 'taxRate', tax);
      await enter(tester, 'stock', stock);
      await save(tester);

      await search(tester, barcode);
      expect(find.text(name), findsOneWidget);
    }
  });
}
