import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_app/features/products/domain/entities/product.dart';
import 'package:shop_app/features/products/domain/repositories/products_repository.dart';
import 'package:shop_app/features/products/presentation/providers/products_providers.dart';

Product _p(int id, String title, String category, double price, double rate) =>
    Product(
      id: id,
      title: title,
      price: price,
      description: '',
      category: category,
      imageUrl: '',
      rating: rate,
      ratingCount: 1,
    );

class _FakeRepository implements ProductsRepository {
  @override
  @override
  Future<void> create(Product product) async {}

  @override
  Future<void> update(Product product) async {}

  @override
  Future<void> delete(int id) async {}
  Future<List<Product>> getProducts() async => [
    _p(1, 'گوشی موبایل نووا', 'موبایل', 20000000, 4.5),
    _p(2, 'پیراهن مردانه', 'پوشاک', 1000000, 4.0),
    _p(3, 'مانتو زنانه', 'پوشاک', 3000000, 4.8),
  ];
}

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        productsRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(productsProvider.future);
  });

  List<Product> result() => container.read(filteredProductsProvider).value!;

  test('categories are derived from products', () {
    expect(container.read(categoriesProvider), ['موبایل', 'پوشاک']);
  });

  test('filters by category', () {
    container.read(selectedCategoryProvider.notifier).state = 'پوشاک';
    expect(result().map((p) => p.id), containsAll([2, 3]));
    expect(result(), hasLength(2));
  });

  test('filters by search query', () {
    container.read(searchQueryProvider.notifier).state = 'مانتو';
    expect(result().single.id, 3);
  });

  test('sorts by price ascending and descending', () {
    container.read(productSortProvider.notifier).state = ProductSort.priceAsc;
    expect(result().map((p) => p.id), [2, 3, 1]);

    container.read(productSortProvider.notifier).state = ProductSort.priceDesc;
    expect(result().map((p) => p.id), [1, 3, 2]);
  });
}