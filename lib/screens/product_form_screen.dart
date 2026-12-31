import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/product_repository.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/validators.dart';

/// Used for both adding (no [product]) and editing (existing [product]).
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.initialBarcode});

  final Product? product;
  final String? initialBarcode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _barcode = TextEditingController(
    text: widget.product?.barcodeNo ?? widget.initialBarcode,
  );
  late final _name = TextEditingController(text: widget.product?.productName);
  late final _category = TextEditingController(text: widget.product?.category);
  late final _unitPrice = TextEditingController(
    text: widget.product?.unitPrice.toString(),
  );
  late final _taxRate = TextEditingController(
    text: widget.product?.taxRate.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stockInfo?.toString(),
  );

  String? _barcodeError;
  bool _saving = false;

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    for (final c in [
      _barcode,
      _name,
      _category,
      _unitPrice,
      _taxRate,
      _stock,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The tax-included price, or null while the inputs are not valid yet.
  double? get _price {
    if (Validators.unitPrice(_unitPrice.text) != null ||
        Validators.taxRate(_taxRate.text) != null) {
      return null;
    }
    return Product.calculatePrice(
      Validators.parseDecimal(_unitPrice.text)!,
      int.parse(_taxRate.text.trim()),
    );
  }

  Future<void> _save() async {
    setState(() => _barcodeError = null);
    if (!_formKey.currentState!.validate()) return;

    final product = Product(
      barcodeNo: _barcode.text.trim(),
      productName: _name.text.trim(),
      category: _category.text.trim(),
      unitPrice: Validators.parseDecimal(_unitPrice.text)!,
      taxRate: int.parse(_taxRate.text.trim()),
      stockInfo: int.tryParse(_stock.text.trim()),
    );

    setState(() => _saving = true);
    final provider = context.read<ProductProvider>();
    try {
      await (_isEditing ? provider.update(product) : provider.add(product));
      if (mounted) Navigator.pop(context, true);
    } on DuplicateBarcodeException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _barcodeError = 'This barcode already exists';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The product could not be saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = _price;
    const number = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Product' : 'Add Product')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The barcode is the primary key, so it cannot be edited.
                    _field(
                      'barcode',
                      'Barcode',
                      _barcode,
                      Validators.barcode,
                      enabled: !_isEditing,
                      error: _barcodeError,
                    ),
                    _field(
                      'name',
                      'Product name',
                      _name,
                      (v) => Validators.requiredText(v, 'Product name'),
                    ),
                    _field(
                      'category',
                      'Category',
                      _category,
                      (v) => Validators.requiredText(v, 'Category'),
                    ),
                    _field(
                      'unitPrice',
                      'Unit price (₺)',
                      _unitPrice,
                      Validators.unitPrice,
                      keyboard: number,
                    ),
                    _field(
                      'taxRate',
                      'Tax rate (%)',
                      _taxRate,
                      Validators.taxRate,
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      'stock',
                      'Stock (optional)',
                      _stock,
                      Validators.stock,
                      keyboard: TextInputType.number,
                    ),
                    Text(
                      'Price (tax included): '
                      '${price == null ? '-' : '₺${price.toStringAsFixed(2)}'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _saving ? null : _save,
                            child: const Text('Save'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller,
    FormFieldValidator<String> validator, {
    TextInputType? keyboard,
    bool enabled = true,
    String? error,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: Key(key),
        controller: controller,
        validator: validator,
        enabled: enabled,
        keyboardType: keyboard,
        forceErrorText: error,
        // Rebuild so the calculated price follows the typed values.
        onChanged: (_) => setState(() => _barcodeError = null),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
