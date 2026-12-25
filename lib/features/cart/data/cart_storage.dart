import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../products/data/models/product_model.dart';
import '../domain/entities/cart_item.dart';

class CartStorage {
  const CartStorage(this._prefs);

  static const _key = 'cart_items_v1';

  final SharedPreferences _prefs;

  List<CartItem> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final entry in list)
          CartItem(
            product: ProductModel.fromJson(
              (entry as Map<String, dynamic>)['product']
              as Map<String, dynamic>,
            ),
            quantity: entry['quantity'] as int,
          ),
      ];
    } catch (_) {
      // داده‌ی خراب نباید اپ را کرش کند؛ سبد خالی شروع می‌شود.
      return [];
    }
  }

  Future<void> save(List<CartItem> items) {
    final json = jsonEncode([
      for (final item in items)
        {
          'product': ProductModel.fromEntity(item.product).toJson(),
          'quantity': item.quantity,
        },
    ]);
    return _prefs.setString(_key, json);
  }
}