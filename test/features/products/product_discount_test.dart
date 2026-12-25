import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/cart/domain/entities/cart_item.dart';
import 'package:shop_app/features/products/domain/entities/product.dart';

Product _p({int discount = 0}) => Product(
  id: 1,
  title: 't',
  price: 1000000,
  description: '',
  category: 'c',
  imageUrl: '',
  rating: 4,
  ratingCount: 1,
  discountPercent: discount,
);

void main() {
  test('finalPrice applies the discount', () {
    expect(_p(discount: 25).finalPrice, 750000);
    expect(_p(discount: 25).hasDiscount, isTrue);
  });

  test('no discount keeps the original price', () {
    expect(_p().finalPrice, 1000000);
    expect(_p().hasDiscount, isFalse);
  });

  test('cart item total uses the final price', () {
    final item = CartItem(product: _p(discount: 50), quantity: 2);
    expect(item.total, 1000000);
  });
}