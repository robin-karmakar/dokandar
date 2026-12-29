import 'package:dokandar/models/cart_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cart item subtotal is price times quantity', () {
    final item = CartItem(
      productId: 'p1',
      name: 'Demo Product',
      price: 50,
      availableStock: 10,
    );

    item.quantity = 3;

    expect(item.subtotal, 150);
  });
}