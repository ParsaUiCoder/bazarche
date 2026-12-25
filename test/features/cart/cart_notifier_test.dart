import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_app/core/storage/preferences_provider.dart';
import 'package:shop_app/features/cart/presentation/providers/cart_providers.dart';
import 'package:shop_app/features/products/domain/entities/product.dart';

const _backpack = Product(
  id: 1,
  title: 'Backpack',
  price: 10,
  description: 'desc',
  category: 'bags',
  imageUrl: '',
  rating: 4,
  ratingCount: 10,
);

const _shirt = Product(
  id: 2,
  title: 'Shirt',
  price: 20.5,
  description: 'desc',
  category: 'clothes',
  imageUrl: '',
  rating: 3,
  ratingCount: 5,
);

ProviderContainer _makeContainer(SharedPreferences prefs) {
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('starts empty', () {
    final container = _makeContainer(prefs);

    expect(container.read(cartProvider), isEmpty);
    expect(container.read(cartCountProvider), 0);
    expect(container.read(cartTotalProvider), 0);
  });

  test('adding the same product twice increases its quantity', () {
    final container = _makeContainer(prefs);
    final cart = container.read(cartProvider.notifier);

    cart.add(_backpack);
    cart.add(_backpack);

    expect(container.read(cartProvider), hasLength(1));
    expect(container.read(cartQuantityProvider(1)), 2);
  });

  test('count and total are calculated correctly', () {
    final container = _makeContainer(prefs);
    final cart = container.read(cartProvider.notifier);

    cart.add(_backpack);
    cart.add(_backpack);
    cart.add(_shirt);

    expect(container.read(cartCountProvider), 3);
    expect(container.read(cartTotalProvider), 40.5);
  });

  test('decrement removes the item when quantity reaches zero', () {
    final container = _makeContainer(prefs);
    final cart = container.read(cartProvider.notifier);

    cart.add(_backpack);
    cart.decrement(1);

    expect(container.read(cartProvider), isEmpty);
  });

  test('quantity never exceeds the maximum', () {
    final container = _makeContainer(prefs);
    final cart = container.read(cartProvider.notifier);

    cart.add(_backpack);
    for (var i = 0; i < 150; i++) {
      cart.increment(1);
    }

    expect(container.read(cartQuantityProvider(1)), CartNotifier.maxQuantity);
  });

  test('remove and clear work', () {
    final container = _makeContainer(prefs);
    final cart = container.read(cartProvider.notifier);

    cart.add(_backpack);
    cart.add(_shirt);
    cart.remove(1);
    expect(container.read(cartProvider), hasLength(1));

    cart.clear();
    expect(container.read(cartProvider), isEmpty);
  });

  test('cart survives an app restart (persistence)', () {
    final first = _makeContainer(prefs);
    first.read(cartProvider.notifier).add(_shirt);
    first.read(cartProvider.notifier).add(_shirt);

    // یک ProviderContainer جدید = اجرای دوباره‌ی اپ
    final second = _makeContainer(prefs);

    expect(second.read(cartProvider), hasLength(1));
    expect(second.read(cartQuantityProvider(2)), 2);
    expect(second.read(cartProvider).first.product.title, 'Shirt');
  });
}