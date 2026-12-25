import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';
import '../domain/review.dart';

class ReviewsRepository {
  const ReviewsRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'reviews';
  static const _select = '*, products(title)';

  Future<List<Review>> forProduct(int productId) async {
    try {
      final rows = await _client
          .from(_table)
          .select(_select)
          .eq('product_id', productId)
          .order('created_at', ascending: false);
      return rows.map(Review.fromJson).toList();
    } catch (_) {
      throw const AppFailure('دریافت نظرات ناموفق بود.');
    }
  }

  /// برای ادمین: همه‌ی نظرات.
  Future<List<Review>> all() async {
    try {
      final rows = await _client
          .from(_table)
          .select(_select)
          .order('created_at', ascending: false);
      return rows.map(Review.fromJson).toList();
    } catch (_) {
      throw const AppFailure('دریافت نظرات ناموفق بود.');
    }
  }

  Future<void> add(int productId, int rating, String comment) =>
      _guard(() => _client.from(_table).insert({
        'product_id': productId,
        'rating': rating,
        'comment': comment.trim(),
      }));

  Future<void> delete(int id) =>
      _guard(() => _client.from(_table).delete().eq('id', id));

  Future<void> _guard(Future<dynamic> Function() action) async {
    try {
      await action();
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const AppFailure('قبلاً برای این کالا نظر ثبت کرده‌اید.');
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