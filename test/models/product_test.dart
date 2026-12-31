import 'package:flutter_test/flutter_test.dart';
import 'package:product_barcode_app/models/product.dart';

void main() {
  test('price is the unit price plus tax, rounded to two decimals', () {
    expect(Product.calculatePrice(100, 20), 120);
    expect(Product.calculatePrice(9.99, 18), 11.79);
    expect(Product.calculatePrice(50, 0), 50);
  });

  test('a product without stock survives a map round trip', () {
    final product = Product(
      barcodeNo: '0012',
      productName: 'Milk',
      category: 'Dairy',
      unitPrice: 10,
      taxRate: 10,
    );

    final map = product.toMap();
    expect(map['BarcodeNo'], '0012');
    expect(map['Price'], 11);
    expect(map['StockInfo'], isNull);
    expect(Product.fromMap(map).toMap(), map);
  });
}
