import 'package:flutter_test/flutter_test.dart';
import 'package:product_barcode_app/utils/validators.dart';

void main() {
  test('required text rejects empty and blank values', () {
    expect(Validators.requiredText('', 'Category'), 'Category is required');
    expect(Validators.requiredText('   ', 'Category'), 'Category is required');
    expect(Validators.requiredText('Dairy', 'Category'), isNull);
  });

  test('barcode accepts only letters, digits and hyphens', () {
    expect(Validators.barcode(''), 'Barcode is required');
    expect(Validators.barcode('12 34'), isNotNull);
    expect(Validators.barcode('8690000000012'), isNull);
  });

  test('unit price must be a positive number', () {
    for (final bad in ['', 'abc', '-5', '0', 'NaN', 'Infinity']) {
      expect(Validators.unitPrice(bad), isNotNull, reason: bad);
    }
    expect(Validators.unitPrice('12.50'), isNull);
    expect(Validators.unitPrice('12,50'), isNull);
  });

  test('tax rate must be a whole number from 0 to 100', () {
    for (final bad in ['', '-1', '101', '1.5']) {
      expect(Validators.taxRate(bad), isNotNull, reason: bad);
    }
    expect(Validators.taxRate('0'), isNull);
    expect(Validators.taxRate('100'), isNull);
  });

  test('stock is optional but cannot be negative', () {
    expect(Validators.stock(''), isNull);
    expect(Validators.stock('0'), isNull);
    expect(Validators.stock('-1'), 'Stock cannot be negative');
    expect(Validators.stock('abc'), isNotNull);
  });

  test('decimal parsing accepts a comma', () {
    expect(Validators.parseDecimal(' 12,50 '), 12.5);
  });
}
