import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/preferences_provider.dart';
import '../../../products/domain/entities/product.dart';
import '../../data/cart_storage.dart';
import '../../domain/entities/cart_item.dart';

final cartStorageProvider = Provider<CartStorage>((ref) {
  return CartStorage(ref.watch(sharedPreferencesProvider));
});

class CartNotifier extends Notifier<List<CartItem>> {
  static const maxQuantity = 99;

  @override
  List<CartItem> build() => ref.watch(cartStorageProvider).load();

  void add(Product product) {
    final exists = state.any((i) => i.product.id == product.id);
    if (exists) {
      increment(product.id);
    } else {
      _update([...state, CartItem(product: product, quantity: 1)]);
    }
  }

  void increment(int id) {
    _update([
      for (final item in state)
        if (item.product.id == id)
          item.copyWith(quantity: min(item.quantity + 1, maxQuantity))
        else
          item,
    ]);
  }

  /// با رسیدن تعداد به صفر، آیتم از سبد حذف می‌شود.
  void decrement(int id) {
    _update([
      for (final item in state)
        if (item.product.id == id)
          item.copyWith(quantity: item.quantity - 1)
        else
          item,
    ].where((i) => i.quantity > 0).toList());
  }

  void remove(int id) {
    _update(state.where((i) => i.product.id != id).toList());
  }

  void clear() => _update(<CartItem>[]);

  void _update(List<CartItem> items) {
    state = items;
    ref.read(cartStorageProvider).save(items);
  }
}

final cartProvider =
NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

/// مجموع تعداد کالاها (برای نشانگر روی آیکن سبد).
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, i) => sum + i.quantity);
});

/// جمع کل قیمت.
final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).fold(0.0, (sum, i) => sum + i.total);
});

/// تعداد یک محصول مشخص در سبد (صفر یعنی در سبد نیست).
final cartQuantityProvider = Provider.family<int, int>((ref, id) {
  for (final item in ref.watch(cartProvider)) {
    if (item.product.id == id) return item.quantity;
  }
  return 0;
});