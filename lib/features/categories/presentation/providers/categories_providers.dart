import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../products/presentation/providers/products_providers.dart';
import '../../data/categories_repository.dart';
import '../../domain/entities/product_category.dart';

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(Supabase.instance.client);
});

final categoryItemsProvider = FutureProvider<List<ProductCategory>>((ref) {
  return ref.watch(categoriesRepositoryProvider).fetch();
});

/// دسته‌های قابل نمایش؛ اگر جدول در دسترس نبود، از روی خود محصولات ساخته می‌شود.
final displayCategoriesProvider = Provider<List<ProductCategory>>((ref) {
  final items = ref.watch(categoryItemsProvider).valueOrNull;
  if (items != null && items.isNotEmpty) return items;

  final names = ref.watch(categoriesProvider);
  return [
    for (var i = 0; i < names.length; i++)
      ProductCategory(id: -(i + 1), name: names[i], icon: 'category', sortOrder: i),
  ];
});

final categoryNamesProvider = Provider<List<String>>((ref) {
  return ref.watch(displayCategoriesProvider).map((c) => c.name).toList();
});