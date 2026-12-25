import '../../domain/entities/product.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_supabase_data_source.dart';
import '../models/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl(this._remote);

  final ProductsSupabaseDataSource _remote;

  @override
  Future<List<Product>> getProducts() => _remote.fetchProducts();

  @override
  Future<void> create(Product product) =>
      _remote.create(ProductModel.fromEntity(product));

  @override
  Future<void> update(Product product) =>
      _remote.update(ProductModel.fromEntity(product));

  @override
  Future<void> delete(int id) => _remote.delete(id);
}