import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

/// Holds the products on screen and refreshes the UI after every change.
class ProductProvider extends ChangeNotifier {
  ProductProvider(this._repository);
  final ProductRepository _repository;

  List<Product> _all = [];
  String? _searchedBarcode;

  bool get isFiltered => _searchedBarcode != null;

  /// Every product, or only the searched one while a search is active.
  List<Product> get products => isFiltered
      ? _all.where((p) => p.barcodeNo == _searchedBarcode).toList()
      : List.unmodifiable(_all);

  Future<void> load() async {
    _all = await _repository.getAll();
    notifyListeners();
  }

  /// Queries the database. Returns false if the barcode does not exist.
  Future<bool> search(String barcodeNo) async {
    final product = await _repository.findByBarcode(barcodeNo);
    _searchedBarcode = product?.barcodeNo;
    notifyListeners();
    return product != null;
  }

  void clearSearch() {
    _searchedBarcode = null;
    notifyListeners();
  }

  Future<void> add(Product product) async {
    await _repository.insert(product);
    _searchedBarcode = null;
    await load();
  }

  Future<void> update(Product product) async {
    await _repository.update(product);
    await load();
  }

  Future<void> delete(String barcodeNo) async {
    await _repository.delete(barcodeNo);
    if (_searchedBarcode == barcodeNo) _searchedBarcode = null;
    await load();
  }
}
