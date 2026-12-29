import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';

class ProductsTab extends StatelessWidget {
  ProductsTab({super.key});

  final FirestoreService _firestoreService = FirestoreService();
  final int lowStockThreshold = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          CurvedHeader(
            title: 'Products',
            actions: [
              HeaderIconButton(
                icon: Icons.add_rounded,
                tooltip: 'Add Product',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddProductScreen()),
                  );
                },
              ),
            ],
          ),
          Expanded(child: WaveBackground(child: _buildProductList())),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return StreamBuilder<List<Product>>(
      stream: _firestoreService.getProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No products yet. Add one!'));
        }

        final products = snapshot.data!;
        final lowStockCount = products.where((p) => p.stock <= lowStockThreshold).length;
        final hasWarning = lowStockCount > 0;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: products.length + (hasWarning ? 1 : 0),
          itemBuilder: (context, index) {
            if (hasWarning && index == 0) {
              return _buildLowStockBanner(lowStockCount);
            }
            final product = products[hasWarning ? index - 1 : index];
            return _buildProductCard(context, product);
          },
        );
      },
    );
  }

  Widget _buildLowStockBanner(int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count product(s) running low on stock',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final isLowStock = product.stock <= lowStockThreshold;
    final accent = isLowStock ? const Color(0xFFDC2626) : AppColors.primary;
    final accentBg = isLowStock ? const Color(0xFFFEE2E2) : const Color(0xFFD8EFE2);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: Key(product.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Delete Product'),
              content: Text('Delete "${product.name}"?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
        },
        onDismissed: (direction) {
          _firestoreService.deleteProduct(product.id);
        },
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: accentBg,
              child: Icon(Icons.inventory_2_outlined, color: accent),
            ),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('Barcode: ${product.barcode}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditProductScreen(product: product)),
              );
            },
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '৳${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                Text(
                  'Stock: ${product.stock}',
                  style: TextStyle(
                    color: isLowStock ? accent : AppColors.textMuted,
                    fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
