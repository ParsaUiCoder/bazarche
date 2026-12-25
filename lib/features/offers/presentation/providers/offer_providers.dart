import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/offer_repository.dart';
import '../../domain/offer_timer.dart';

final offerRepositoryProvider = Provider<OfferRepository>((ref) {
  return OfferRepository(Supabase.instance.client);
});

final offerTimerProvider = FutureProvider<OfferTimer?>((ref) {
  return ref.watch(offerRepositoryProvider).fetch();
});