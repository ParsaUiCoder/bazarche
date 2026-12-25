import '../entities/product.dart';

abstract interface class ProductsRepository {
  Future<List<Product>> getProducts();
  Future<void> create(Product product);
  Future<void> update(Product product);
  Future<void> delete(int id);
}