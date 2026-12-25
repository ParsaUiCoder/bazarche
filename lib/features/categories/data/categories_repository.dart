import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';
import '../domain/entities/product_category.dart';

class CategoriesRepository {
  const CategoriesRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'categories';

  Future<List<ProductCategory>> fetch() async {
    try {
      final rows =
      await _client.from(_table).select().order('sort_order').order('id');
      return rows.map(ProductCategory.fromJson).toList();
    } catch (_) {
      throw const AppFailure('دریافت دسته‌بندی‌ها ناموفق بود.');
    }
  }

  Future<void> create(String name, String icon, {required int sortOrder}) =>
      _guard(() => _client
          .from(_table)
          .insert({'name': name, 'icon': icon, 'sort_order': sortOrder}));

  /// با تغییر نام، دسته‌ی کالاهای مرتبط هم به‌روز می‌شود.
  Future<void> update(
      int id, {
        required String oldName,
        required String name,
        required String icon,
      }) =>
      _guard(() async {
        await _client
            .from(_table)
            .update({'name': name, 'icon': icon}).eq('id', id);
        if (oldName != name) {
          await _client
              .from('products')
              .update({'category': name}).eq('category', oldName);
        }
      });

  Future<void> delete(int id) =>
      _guard(() => _client.from(_table).delete().eq('id', id));

  Future<void> _guard(Future<dynamic> Function() action) async {
    try {
      await action();
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const AppFailure('این دسته‌بندی قبلاً وجود دارد.');
      }
      if (e.code == '42501') {
        throw const AppFailure('اجازه‌ی این کار را ندارید.');
      }
      throw const AppFailure('ذخیره‌ی تغییرات ناموفق بود.');
    } catch (_) {
      throw const AppFailure('اتصال اینترنت برقرار نیست.');
    }
  }
}