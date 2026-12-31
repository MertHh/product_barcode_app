/// One row of ProductTable.
class Product {
  Product({
    required this.barcodeNo,
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.taxRate,
    this.stockInfo,
  }) : price = calculatePrice(unitPrice, taxRate);

  final String barcodeNo;
  final String productName;
  final String category;
  final double unitPrice;
  final int taxRate;

  /// Final price including tax. Always derived from [unitPrice] and [taxRate].
  final double price;

  /// Null means the stock is unknown.
  final int? stockInfo;

  static double calculatePrice(double unitPrice, int taxRate) =>
      (unitPrice * (100 + taxRate)).round() / 100;

  Map<String, Object?> toMap() => {
    'BarcodeNo': barcodeNo,
    'ProductName': productName,
    'Category': category,
    'UnitPrice': unitPrice,
    'TaxRate': taxRate,
    'Price': price,
    'StockInfo': stockInfo,
  };

  factory Product.fromMap(Map<String, Object?> map) => Product(
    barcodeNo: map['BarcodeNo'] as String,
    productName: map['ProductName'] as String,
    category: map['Category'] as String,
    unitPrice: (map['UnitPrice'] as num).toDouble(),
    taxRate: map['TaxRate'] as int,
    stockInfo: map['StockInfo'] as int?,
  );
}
