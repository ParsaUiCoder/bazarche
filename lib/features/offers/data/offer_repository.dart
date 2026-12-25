import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/app_failure.dart';
import '../domain/offer_timer.dart';

class OfferRepository {
  const OfferRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'offer_timer';

  Future<OfferTimer?> fetch() async {
    try {
      final row =
      await _client.from(_table).select().eq('id', 1).maybeSingle();
      return row == null ? null : OfferTimer.fromJson(row);
    } catch (_) {
      throw const AppFailure('دریافت تنظیمات پیشنهاد ویژه ناموفق بود.');
    }
  }

  Future<void> save({required bool enabled, required DateTime endsAt}) async {
    try {
      await _client.from(_table).upsert({
        'id': 1,
        'enabled': enabled,
        'ends_at': endsAt.toUtc().toIso8601String(),
      });
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const AppFailure('اجازه‌ی این کار را ندارید.');
      }
      throw const AppFailure('ذخیره‌ی تغییرات ناموفق بود.');
    } catch (_) {
      throw const AppFailure('اتصال اینترنت برقرار نیست.');
    }
  }
}