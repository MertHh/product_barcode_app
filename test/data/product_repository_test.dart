import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:product_barcode_app/data/product_database.dart';
import 'package:product_barcode_app/data/product_repository.dart';
import 'package:product_barcode_app/models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Product sample({
  String barcode = '111',
  String name = 'Milk',
  int? stock = 5,
}) => Product(
  barcodeNo: barcode,
  productName: name,
  category: 'Dairy',
  unitPrice: 10,
  taxRate: 10,
  stockInfo: stock,
);

void main() {
  late Directory folder;
  late String dbPath;
  late Database db;
  late ProductRepository repository;

  Future<void> open() async {
    db = await openProductDatabase(databaseFactoryFfi, dbPath);
    repository = ProductRepository(db);
  }

  setUp(() async {
    sqfliteFfiInit();
    folder = await Directory.systemTemp.createTemp('product_db_test');
    dbPath = p.join(folder.path, 'products.db');
    await open();
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('finds an inserted product by barcode', () async {
    await repository.insert(sample());
    expect((await repository.findByBarcode('111'))?.productName, 'Milk');
    expect(await repository.findByBarcode('999'), isNull);
  });

  test('stores a product without stock', () async {
    await repository.insert(sample(stock: null));
    expect((await repository.findByBarcode('111'))!.stockInfo, isNull);
  });

  test('rejects a duplicate barcode and keeps the original', () async {
    await repository.insert(sample());
    await expectLater(
      repository.insert(sample(name: 'Other')),
      throwsA(isA<DuplicateBarcodeException>()),
    );
    expect((await repository.getAll()).single.productName, 'Milk');
  });

  test('the database itself rejects negative stock', () async {
    await expectLater(
      repository.insert(sample(stock: -1)),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('updates only the matching product', () async {
    await repository.insert(sample());
    await repository.insert(sample(barcode: '222', name: 'Bread'));
    await repository.update(sample(name: 'Skimmed Milk', stock: null));

    final updated = await repository.findByBarcode('111');
    expect(updated!.productName, 'Skimmed Milk');
    expect(updated.stockInfo, isNull);
    expect((await repository.findByBarcode('222'))!.productName, 'Bread');
  });

  test('deletes only the matching product', () async {
    await repository.insert(sample());
    await repository.insert(sample(barcode: '222', name: 'Bread'));
    await repository.delete('111');
    expect((await repository.getAll()).single.barcodeNo, '222');
  });

  test('data is still there after closing and reopening', () async {
    await repository.insert(sample());
    await db.close();
    await open();
    expect((await repository.getAll()).single.productName, 'Milk');
  });
}
