import 'package:product_barcode_app/data/product_repository.dart';
import 'package:product_barcode_app/models/product.dart';

/// In-memory stand-in: widget tests cannot wait for real database I/O.
class FakeProductRepository implements ProductRepository {
  FakeProductRepository([List<Product> initial = const []])
    : _items = {for (final p in initial) p.barcodeNo: p};

  final Map<String, Product> _items;

  @override
  Future<List<Product>> getAll() async => _items.values.toList();

  @override
  Future<Product?> findByBarcode(String barcodeNo) async => _items[barcodeNo];

  @override
  Future<void> insert(Product product) async {
    if (_items.containsKey(product.barcodeNo)) {
      throw DuplicateBarcodeException(product.barcodeNo);
    }
    _items[product.barcodeNo] = product;
  }

  @override
  Future<void> update(Product product) async =>
      _items[product.barcodeNo] = product;

  @override
  Future<void> delete(String barcodeNo) async => _items.remove(barcodeNo);
}
