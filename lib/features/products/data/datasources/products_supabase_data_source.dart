import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/app_failure.dart';
import '../models/product_model.dart';

class ProductsSupabaseDataSource {
  const ProductsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  static const _table = 'products';

  Future<List<ProductModel>> fetchProducts() async {
    try {
      final rows = await _client.from(_table).select().order('id');
      return rows.map((e) => ProductModel.fromJson(_rowToJson(e))).toList();
    } catch (_) {
      throw const AppFailure('دریافت محصولات ناموفق بود. اتصال را بررسی کنید.');
    }
  }

  Future<void> create(ProductModel p) =>
      _guard(() => _client.from(_table).insert(_toRow(p)));

  Future<void> update(ProductModel p) =>
      _guard(() => _client.from(_table).update(_toRow(p)).eq('id', p.id));

  Future<void> delete(int id) =>
      _guard(() => _client.from(_table).delete().eq('id', id));

  Future<void> _guard(Future<dynamic> Function() action) async {
    try {
      await action();
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const AppFailure('اجازه‌ی این کار را ندارید.');
      }
      throw const AppFailure('ذخیره‌ی تغییرات ناموفق بود.');
    } catch (_) {
      throw const AppFailure('اتصال اینترنت برقرار نیست.');
    }
  }

  Map<String, dynamic> _rowToJson(Map<String, dynamic> r) => {
    'id': r['id'],
    'title': r['title'],
    'price': r['price'],
    'description': r['description'],
    'category': r['category'],
    'image': r['image'],
    'more': r['more'] ?? const [],
    'specs': r['specs'] ?? const {},
    'discount': r['discount'],
    'rating': {'rate': r['rating_rate'], 'count': r['rating_count']},
    'stock': r['stock'],
    'made_to_order': r['made_to_order'],
    'lead_days': r['lead_days'],
  };

  Map<String, dynamic> _toRow(ProductModel p) => {
    'title': p.title,
    'price': p.price,
    'description': p.description,
    'category': p.category,
    'image': p.imageUrl,
    'more': p.images.length > 1 ? p.images.sublist(1) : <String>[],
    'specs': p.specs,
    'discount': p.discountPercent,
    'stock': p.stock,
    'made_to_order': p.madeToOrder,
    'lead_days': p.leadDays,
  };
}