import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/validators.dart';
import '../widgets/product_card.dart';
import 'product_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_searchKey.currentState!.validate()) return;
    final barcode = _searchController.text.trim();
    final found = await context.read<ProductProvider>().search(barcode);
    if (found || !mounted) return;

    final add = await _ask(
      title: 'Product not found',
      message: 'Product not found. Would you like to add a new product?',
      cancel: 'No',
      confirm: 'Yes',
    );
    if (add) await _openForm(barcode: barcode);
  }

  void _showAll() {
    _searchController.clear();
    context.read<ProductProvider>().clearSearch();
  }

  /// Opens the shared form: with [product] it edits, otherwise it adds.
  Future<void> _openForm({Product? product, String? barcode}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            ProductFormScreen(product: product, initialBarcode: barcode),
      ),
    );
    if (saved != true || !mounted) return;
    if (product == null) _searchController.clear();
    _showMessage(product == null ? 'Product added' : 'Product updated');
  }

  Future<void> _delete(Product product) async {
    final confirmed = await _ask(
      title: 'Delete product',
      message: 'Are you sure you want to delete "${product.productName}"?',
      cancel: 'Cancel',
      confirm: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await context.read<ProductProvider>().delete(product.barcodeNo);
    if (!mounted) return;
    _searchController.clear();
    _showMessage('Product deleted');
  }

  Future<bool> _ask({
    required String title,
    required String message,
    required String cancel,
    required String confirm,
  }) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    return answer ?? false;
  }

  void _showMessage(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final products = provider.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Store Products')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildSearchBar(provider.isFiltered)),
            if (products.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No products yet')),
                ),
              )
            else
              SliverPadding(
                // Bottom space keeps the last card clear of the add button.
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                sliver: SliverGrid.builder(
                  // As many columns as fit, each at most 400 pixels wide.
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    mainAxisExtent: MediaQuery.textScalerOf(context).scale(230),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      key: ValueKey(product.barcodeNo),
                      product: product,
                      onEdit: () => _openForm(product: product),
                      onDelete: () => _delete(product),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isFiltered) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _searchKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('search'),
                    controller: _searchController,
                    validator: Validators.barcode,
                    onFieldSubmitted: (_) => _search(),
                    decoration: const InputDecoration(
                      labelText: 'Barcode',
                      prefixIcon: Icon(Icons.qr_code),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _search,
                    child: const Text('Search'),
                  ),
                ),
              ],
            ),
            if (isFiltered)
              TextButton.icon(
                onPressed: _showAll,
                icon: const Icon(Icons.clear),
                label: const Text('Show all'),
              ),
          ],
        ),
      ),
    );
  }
}
