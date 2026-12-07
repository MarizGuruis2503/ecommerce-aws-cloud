import 'package:ecommerce_app/models/product.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cart provider totals quantities and price correctly', () {
    final provider = CartProvider();
    final product = Product(
      id: 1,
      title: 'Example Product',
      price: 19.99,
      description: 'A sample product',
      category: 'electronics',
      image: 'https://example.com/image.png',
      rating: 4.5,
      ratingCount: 10,
    );

    provider.addToCart(product);
    provider.addToCart(product);

    expect(provider.itemCount, 2);
    expect(provider.totalPrice, 39.98);
    expect(provider.items.first.quantity, 2);
  });
}
