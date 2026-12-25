import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.description,
    required super.category,
    required super.imageUrl,
    required super.rating,
    required super.ratingCount,
    super.discountPercent = 0,
    super.images = const [],
    super.specs = const {},
    super.stock = 0,
    super.madeToOrder = false,
    super.leadDays = 7,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rating = (json['rating'] as Map<String, dynamic>?) ?? const {};
    final image = json['image'] as String? ?? '';
    final more = (json['more'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final specs = (json['specs'] as Map<String, dynamic>? ?? const {})
        .map((k, v) => MapEntry(k, v.toString()));

    return ProductModel(
      id: json['id'] as int,
      title: (json['title'] as String).trim(),
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      imageUrl: image,
      rating: (rating['rate'] as num?)?.toDouble() ?? 0,
      ratingCount: (rating['count'] as num?)?.toInt() ?? 0,
      discountPercent: (json['discount'] as num?)?.toInt() ?? 0,
      images: [if (image.isNotEmpty) image, ...more],
      specs: specs,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      madeToOrder: json['made_to_order'] as bool? ?? false,
      leadDays: (json['lead_days'] as num?)?.toInt() ?? 7,
    );
  }

  factory ProductModel.fromEntity(Product p) => ProductModel(
    id: p.id,
    title: p.title,
    price: p.price,
    description: p.description,
    category: p.category,
    imageUrl: p.imageUrl,
    rating: p.rating,
    ratingCount: p.ratingCount,
    discountPercent: p.discountPercent,
    images: p.images,
    specs: p.specs,
    stock: p.stock,
    madeToOrder: p.madeToOrder,
    leadDays: p.leadDays,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'description': description,
    'category': category,
    'image': imageUrl,
    'more': images.length > 1 ? images.sublist(1) : <String>[],
    'specs': specs,
    'rating': {'rate': rating, 'count': ratingCount},
    'discount': discountPercent,
    'stock': stock,
    'made_to_order': madeToOrder,
    'lead_days': leadDays,
  };
}