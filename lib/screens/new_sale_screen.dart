import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/invoice.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_header.dart';
import 'barcode_scanner_screen.dart';
import 'product_search_sheet.dart';
import 'receipt_screen.dart';

class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final List<CartItem> _cart = [];
  final _discountController = TextEditingController(text: '0');
  String _paymentMethod = 'Cash';
  bool _isSaving = false;

  double get _subtotal => _cart.fold(0, (sum, item) => sum + item.subtotal);

  double get _discount => double.tryParse(_discountController.text.trim()) ?? 0;

  double get _total {
    final t = _subtotal - _discount;
    return t < 0 ? 0 : t;
  }

  @override
  void dispose() {
    _discountController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _addProductToCart(Product product) {
    if (product.stock <= 0) {
      _showMessage('${product.name} is out of stock');
      return;
    }

    setState(() {
      final existingIndex = _cart.indexWhere((item) => item.productId == product.id);
      if (existingIndex != -1) {
        final existing = _cart[existingIndex];
        if (existing.quantity < product.stock) {
          existing.quantity += 1;
        } else {
          _showMessage('No more stock available for ${product.name}');
        }
      } else {
        _cart.add(CartItem(
          productId: product.id,
          name: product.name,
          price: product.price,
          availableStock: product.stock,
        ));
      }
    });
  }

  Future<void> _scanBarcode() async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );

    if (barcode == null) return;

    final product = await _firestoreService.getProductByBarcode(barcode);

    if (!mounted) return;

    if (product == null) {
      _showMessage('Product not found for this barcode');
      return;
    }

    _addProductToCart(product);
  }

  Future<void> _searchProduct() async {
    final product = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ProductSearchSheet(),
    );

    if (product != null) {
      _addProductToCart(product);
    }
  }

  void _incrementQuantity(int index) {
    setState(() {
      final item = _cart[index];
      if (item.quantity < item.availableStock) {
        item.quantity += 1;
      } else {
        _showMessage('No more stock available for ${item.name}');
      }
    });
  }

  void _decrementQuantity(int index) {
    setState(() {
      final item = _cart[index];
      if (item.quantity > 1) {
        item.quantity -= 1;
      } else {
        _cart.removeAt(index);
      }
    });
  }

  Future<void> _completeSale() async {
    if (_cart.isEmpty) {
      _showMessage('Cart is empty');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final invoiceNumber = await _firestoreService.recordInvoice(
        items: _cart,
        discount: _discount,
        paymentMethod: _paymentMethod,
      );

      final invoice = Invoice(
        id: '',
        invoiceNumber: invoiceNumber,
        items: _cart
            .map((item) => InvoiceItem(
                  productId: item.productId,
                  name: item.name,
                  price: item.price,
                  quantity: item.quantity,
                ))
            .toList(),
        subtotal: _subtotal,
        discount: _discount,
        total: _total,
        paymentMethod: _paymentMethod,
        date: Timestamp.now(),
      );

      if (!mounted) return;

      setState(() {
        _cart.clear();
        _discountController.text = '0';
        _isSaving = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReceiptScreen(invoice: invoice)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      _showMessage('Failed to complete sale. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom != 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const CurvedHeader(title: 'New Sale'),
          // Hidden while typing so the summary panel has enough room.
          if (!isKeyboardOpen) _buildActionRow(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    Expanded(child: WaveBackground(child: _buildCart())),
                    if (_cart.isNotEmpty)
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                        child: _buildSummaryPanel(),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Search Product'),
              onPressed: _searchProduct,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan Barcode'),
              onPressed: _scanBarcode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCart() {
    if (_cart.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Cart is empty. Scan or search to add products.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      itemCount: _cart.length,
      itemBuilder: (context, index) {
        final item = _cart[index];
        return Card(
          child: ListTile(
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('৳${item.price.toStringAsFixed(2)} × ${item.quantity}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary),
                  onPressed: () => _decrementQuantity(index),
                ),
                Text(
                  item.quantity.toString(),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: AppColors.primary),
                  onPressed: () => _incrementQuantity(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryPanel() {
    final bottomSafe = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomSafe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal'),
                Text('৳${_subtotal.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Discount'),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(isDense: true, prefixText: '৳ '),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '৳${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildPaymentChip('CASH', 'Cash')),
                const SizedBox(width: 10),
                Expanded(child: _buildPaymentChip('CARD', 'Card')),
              ],
            ),
            const SizedBox(height: 10),
            _isSaving
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _completeSale,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('COMPLETE SALE'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentChip(String label, String method) {
    final selected = _paymentMethod == method;

    return ChoiceChip(
      label: SizedBox(width: double.infinity, child: Text(label, textAlign: TextAlign.center)),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textDark,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => setState(() => _paymentMethod = method),
    );
  }
}
