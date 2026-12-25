import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../data/datasources/products_supabase_data_source.dart';
import '../../data/repositories/products_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';

enum ProductSort {
  newest('جدیدترین'),
  topRated('بیشترین امتیاز'),
  priceAsc('ارزان‌ترین'),
  priceDesc('گران‌ترین');

  const ProductSort(this.label);

  final String label;
}

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepositoryImpl(
    ProductsSupabaseDataSource(Supabase.instance.client),
  );
});

final productsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productsRepositoryProvider).getProducts();
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final productSortProvider =
StateProvider<ProductSort>((ref) => ProductSort.newest);

/// دسته‌بندی‌ها از روی خود محصولات ساخته می‌شوند.
final categoriesProvider = Provider<List<String>>((ref) {
  final products = ref.watch(productsProvider).valueOrNull ?? const [];
  final result = <String>[];
  for (final p in products) {
    if (!result.contains(p.category)) result.add(p.category);
  }
  return result;
});

/// لیست نهایی بعد از جستجو، فیلتر دسته و مرتب‌سازی.
final filteredProductsProvider =
Provider<AsyncValue<List<Product>>>((ref) {
  final query = Formatters.normalize(ref.watch(searchQueryProvider));
  final category = ref.watch(selectedCategoryProvider);
  final sort = ref.watch(productSortProvider);

  return ref.watch(productsProvider).whenData((products) {
    final list = products.where((p) {
      if (category != null && p.category != category) return false;
      if (query.isEmpty) return true;
      return Formatters.normalize(p.title).contains(query) ||
          Formatters.normalize(p.category).contains(query);
    }).toList();

    switch (sort) {
      case ProductSort.newest:
        list.sort((a, b) => b.id.compareTo(a.id));
      case ProductSort.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  });
});

/// محصول را با شناسه پیدا می‌کند؛ اگر نباشد null.
final productByIdProvider =
FutureProvider.family<Product?, int>((ref, id) async {
  final products = await ref.watch(productsProvider.future);
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
});

/// نسخه‌ی هم‌زمان برای انیمیشن Hero.
final cachedProductProvider = Provider.family<Product?, int>((ref, id) {
  final products = ref.watch(productsProvider).valueOrNull;
  if (products == null) return null;
  for (final product in products) {
    if (product.id == id) return product;
  }
  return null;
});

/// محصولات تخفیف‌دار، بیشترین تخفیف اول.
final offersProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider).valueOrNull ?? const <Product>[];
  return products.where((p) => p.hasDiscount).toList()
    ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
});

/// پرنظرترین محصولات بدون تخفیف (جدا از پیشنهادها تا برچسب Hero تکراری نشود).
final popularProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider).valueOrNull ?? const <Product>[];
  final list = products.where((p) => !p.hasDiscount).toList()
    ..sort((a, b) => b.ratingCount.compareTo(a.ratingCount));
  return list.take(8).toList();
});