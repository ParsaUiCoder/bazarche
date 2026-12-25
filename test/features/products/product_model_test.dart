import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/products/data/models/product_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('parses a full product', () {
      final model = ProductModel.fromJson({
        'id': 1,
        'title': 'Backpack',
        'price': 109.95,
        'description': 'A nice backpack',
        'category': "men's clothing",
        'image': 'https://example.com/a.png',
        'rating': {'rate': 3.9, 'count': 120},
      });

      expect(model.id, 1);
      expect(model.title, 'Backpack');
      expect(model.price, 109.95);
      expect(model.rating, 3.9);
      expect(model.ratingCount, 120);
    });

    test('accepts integer price and missing rating', () {
      final model = ProductModel.fromJson({
        'id': 2,
        'title': 'Shirt',
        'price': 22,
        'image': 'https://example.com/b.png',
      });

      expect(model.price, 22.0);
      expect(model.rating, 0);
      expect(model.description, '');
    });
  });
}