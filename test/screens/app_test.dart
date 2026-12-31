import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_barcode_app/main.dart';
import 'package:product_barcode_app/models/product.dart';

import '../fake_product_repository.dart';

final milk = Product(
  barcodeNo: '111',
  productName: 'Milk',
  category: 'Dairy',
  unitPrice: 10,
  taxRate: 10,
  stockInfo: 5,
);
final bread = Product(
  barcodeNo: '222',
  productName: 'Bread',
  category: 'Bakery',
  unitPrice: 20,
  taxRate: 1,
);

Future<void> start(WidgetTester tester, [List<Product>? products]) async {
  await tester.pumpWidget(
    ProductApp(repository: FakeProductRepository(products ?? [milk, bread])),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> search(WidgetTester tester, String barcode) async {
  await tester.enterText(find.byKey(const Key('search')), barcode);
  await tap(tester, find.text('Search'));
}

Future<void> fill(WidgetTester tester, Map<String, String> values) async {
  for (final entry in values.entries) {
    await tester.enterText(find.byKey(Key(entry.key)), entry.value);
  }
  await tester.pump();
}

void main() {
  testWidgets('lists name, price and stock of every product', (tester) async {
    await start(tester);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('₺11.00'), findsOneWidget);
    expect(find.text('Stock: 5'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
    expect(find.text('Stock: Not specified'), findsOneWidget);
  });

  testWidgets('shows a hint when there are no products', (tester) async {
    await start(tester, []);
    expect(find.text('No products yet'), findsOneWidget);
  });

  testWidgets('searching an existing barcode shows only it', (tester) async {
    await start(tester);
    await search(tester, '222');
    expect(find.text('Bread'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
    await tap(tester, find.text('Show all'));
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('searching with an empty field shows an error', (tester) async {
    await start(tester);
    await search(tester, '');
    expect(find.text('Barcode is required'), findsOneWidget);
  });

  testWidgets('an unknown barcode offers to add it, prefilled', (tester) async {
    await start(tester);
    await search(tester, '999');
    expect(
      find.text('Product not found. Would you like to add a new product?'),
      findsOneWidget,
    );
    await tap(tester, find.text('Yes'));
    expect(find.widgetWithText(TextFormField, '999'), findsOneWidget);
  });

  testWidgets('an unknown barcode is reported after a found one', (
    tester,
  ) async {
    await start(tester);
    await search(tester, '222');
    await search(tester, '999');
    expect(find.text('Product not found'), findsOneWidget);
    await tap(tester, find.text('No'));
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Bread'), findsOneWidget);
  });

  testWidgets('saving an empty form shows errors', (tester) async {
    await start(tester);
    await tap(tester, find.text('Add Product'));
    await tap(tester, find.text('Save'));
    expect(find.text('Barcode is required'), findsOneWidget);
    expect(find.text('Product name is required'), findsOneWidget);
    expect(find.text('Category is required'), findsOneWidget);
    expect(find.text('Unit price is required'), findsOneWidget);
  });

  testWidgets('negative stock is not saved', (tester) async {
    await start(tester);
    await tap(tester, find.text('Add Product'));
    await fill(tester, {
      'barcode': '333',
      'name': 'Tea',
      'category': 'Drinks',
      'unitPrice': '50',
      'taxRate': '10',
      'stock': '-1',
    });
    await tap(tester, find.text('Save'));
    expect(find.text('Stock cannot be negative'), findsOneWidget);
  });

  testWidgets('a valid product is added to the list', (tester) async {
    await start(tester);
    await tap(tester, find.text('Add Product'));
    await fill(tester, {
      'barcode': '333',
      'name': 'Tea',
      'category': 'Drinks',
      'unitPrice': '50',
      'taxRate': '10',
    });
    expect(find.text('Price (tax included): ₺55.00'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('₺55.00'), findsOneWidget);
    expect(find.text('Product added'), findsOneWidget);
  });

  testWidgets('a duplicate barcode shows an error on the form', (tester) async {
    await start(tester);
    await tap(tester, find.text('Add Product'));
    await fill(tester, {
      'barcode': '111',
      'name': 'Copy',
      'category': 'Dairy',
      'unitPrice': '1',
      'taxRate': '0',
    });
    await tap(tester, find.text('Save'));
    expect(find.text('This barcode already exists'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('editing updates values but not the barcode', (tester) async {
    await start(tester, [milk]);
    await tap(tester, find.text('Edit'));
    expect(find.text('Edit Product'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byKey(const Key('barcode'))).enabled,
      isFalse,
    );
    await fill(tester, {'name': 'Skimmed Milk', 'stock': ''});
    await tap(tester, find.text('Save'));
    expect(find.text('Skimmed Milk'), findsOneWidget);
    expect(find.text('Stock: Not specified'), findsOneWidget);
    expect(find.text('Product updated'), findsOneWidget);
  });

  testWidgets('cancelling the form changes nothing', (tester) async {
    await start(tester, [milk]);
    await tap(tester, find.text('Edit'));
    await fill(tester, {'name': 'Changed'});
    await tap(tester, find.text('Cancel'));
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('deleting asks for confirmation', (tester) async {
    await start(tester, [milk]);
    await tap(tester, find.text('Delete'));
    await tap(tester, find.text('Cancel'));
    expect(find.text('Milk'), findsOneWidget);

    await tap(tester, find.text('Delete'));
    await tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Product deleted'), findsOneWidget);
  });

  for (final size in const [
    Size(320, 568),
    Size(568, 320),
    Size(800, 1280),
    Size(1920, 1080),
  ]) {
    // Flutter fails a test by itself when a layout overflows.
    testWidgets('screens fit ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final long = Product(
        barcodeNo: '12345678901234567890',
        productName: 'A very long product name that needs several lines ' * 2,
        category: 'A rather long category name for one product',
        unitPrice: 1234567.89,
        taxRate: 20,
        stockInfo: 1234567,
      );
      await start(tester, [long, milk, bread]);
      expect(find.text('Edit'), findsWidgets);
      await tap(tester, find.text('Add Product'));
      await tap(tester, find.text('Save'));
      expect(find.text('Barcode is required'), findsOneWidget);
    });
  }
}
