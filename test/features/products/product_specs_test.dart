import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/products/data/models/product_model.dart';

void main() {
  test('parses gallery images and specs, and round-trips', () {
    final model = ProductModel.fromJson({
      'id': 1,
      'title': 'x',
      'price': 100,
      'image': 'a.png',
      'more': ['b.png', 'c.png'],
      'specs': {'رم': '۸ گیگابایت'},
    });

    expect(model.images, ['a.png', 'b.png', 'c.png']);
    expect(model.specs['رم'], '۸ گیگابایت');

    final again = ProductModel.fromJson(model.toJson());
    expect(again.images, model.images);
    expect(again.specs, model.specs);
  });

  test('missing gallery and specs fall back to defaults', () {
    final model = ProductModel.fromJson({
      'id': 2,
      'title': 'y',
      'price': 5,
      'image': 'a.png',
    });

    expect(model.images, ['a.png']);
    expect(model.specs, isEmpty);
  });
}