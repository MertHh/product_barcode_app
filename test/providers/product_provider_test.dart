import 'package:flutter_test/flutter_test.dart';
import 'package:product_barcode_app/models/product.dart';
import 'package:product_barcode_app/providers/product_provider.dart';

import '../fake_product_repository.dart';

Product item(String barcode, [String name = 'Item']) => Product(
  barcodeNo: barcode,
  productName: name,
  category: 'General',
  unitPrice: 1,
  taxRate: 0,
);

void main() {
  late ProductProvider provider;
  List<String> shown() => provider.products.map((p) => p.barcodeNo).toList();

  setUp(() async {
    provider = ProductProvider(FakeProductRepository([item('1'), item('2')]));
    await provider.load();
  });

  test('a successful search shows only that product', () async {
    expect(await provider.search('2'), isTrue);
    expect(shown(), ['2']);
    provider.clearSearch();
    expect(shown(), ['1', '2']);
  });

  test('a failed search leaves the full list visible', () async {
    await provider.search('2');
    expect(await provider.search('9'), isFalse);
    expect(shown(), ['1', '2']);
  });

  test('adding refreshes the list and notifies listeners', () async {
    var notified = 0;
    provider.addListener(() => notified++);
    await provider.add(item('3'));
    expect(shown(), ['1', '2', '3']);
    expect(notified, greaterThan(0));
  });

  test('updating keeps the search filter and shows the new values', () async {
    await provider.search('2');
    await provider.update(item('2', 'Renamed'));
    expect(provider.products.single.productName, 'Renamed');
  });

  test('deleting the searched product returns to the full list', () async {
    await provider.search('2');
    await provider.delete('2');
    expect(shown(), ['1']);
    expect(provider.isFiltered, isFalse);
  });
}
