import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/reviews_repository.dart';
import '../../domain/review.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository(Supabase.instance.client);
});

final productReviewsProvider =
FutureProvider.autoDispose.family<List<Review>, int>((ref, productId) {
  return ref.watch(reviewsRepositoryProvider).forProduct(productId);
});

final allReviewsProvider = FutureProvider.autoDispose<List<Review>>((ref) {
  return ref.watch(reviewsRepositoryProvider).all();
});