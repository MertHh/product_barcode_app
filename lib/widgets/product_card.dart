import 'package:material_ui/material_ui.dart';

import '../models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget line(String text, [TextStyle? style]) =>
        Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(product.productName, theme.textTheme.titleMedium),
            line(product.category, theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            line(
              '₺${product.price.toStringAsFixed(2)}',
              theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            line(
              '₺${product.unitPrice.toStringAsFixed(2)} '
              '+ ${product.taxRate}% tax',
            ),
            line('Stock: ${product.stockInfo ?? 'Not specified'}'),
            line('Barcode: ${product.barcodeNo}'),
            const Spacer(),
            // Shrinks the buttons instead of overflowing on narrow cards.
            Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                    TextButton.icon(
                      onPressed: onDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
