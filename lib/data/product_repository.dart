import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'product_database.dart';

class DuplicateBarcodeException implements Exception {
  DuplicateBarcodeException(this.barcodeNo);
  final String barcodeNo;

  @override
  String toString() => 'A product with barcode $barcodeNo already exists';
}

/// All SQL access to ProductTable goes through this class.
class ProductRepository {
  ProductRepository(this._db);
  final Database _db;

  Future<List<Product>> getAll() async {
    final rows = await _db.query(
      productTable,
      orderBy: 'ProductName COLLATE NOCASE',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> findByBarcode(String barcodeNo) async {
    final rows = await _db.query(
      productTable,
      where: 'BarcodeNo = ?',
      whereArgs: [barcodeNo],
    );
    return rows.isEmpty ? null : Product.fromMap(rows.first);
  }

  Future<void> insert(Product product) async {
    try {
      await _db.insert(productTable, product.toMap());
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicateBarcodeException(product.barcodeNo);
      }
      rethrow;
    }
  }

  Future<void> update(Product product) => _db.update(
    productTable,
    product.toMap(),
    where: 'BarcodeNo = ?',
    whereArgs: [product.barcodeNo],
  );

  Future<void> delete(String barcodeNo) =>
      _db.delete(productTable, where: 'BarcodeNo = ?', whereArgs: [barcodeNo]);
}
