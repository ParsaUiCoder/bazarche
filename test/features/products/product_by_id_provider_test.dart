import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/products/domain/entities/product.dart';
import 'package:shop_app/features/products/domain/repositories/products_repository.dart';
import 'package:shop_app/features/products/presentation/providers/products_providers.dart';

class _FakeRepository implements ProductsRepository {
  @override
  @override
  Future<void> create(Product product) async {}

  @override
  Future<void> update(Product product) async {}

  @override
  Future<void> delete(int id) async {}
  Future<List<Product>> getProducts() async => const [
    Product(
      id: 1,
      title: 'Backpack',
      price: 10,
      description: 'desc',
      category: 'bags',
      imageUrl: '',
      rating: 4,
      ratingCount: 10,
    ),
    Product(
      id: 2,
      title: 'Shirt',
      price: 20,
      description: 'desc',
      category: 'clothes',
      imageUrl: '',
      rating: 3,
      ratingCount: 5,
    ),
  ];
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        productsRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
    );
    addTearDown(container.dispose);
  });

  test('returns the product with the given id', () async {
    final product = await container.read(productByIdProvider(2).future);

    expect(product, isNotNull);
    expect(product!.title, 'Shirt');
  });

  test('returns null when the id does not exist', () async {
    final product = await container.read(productByIdProvider(99).future);

    expect(product, isNull);
  });
}