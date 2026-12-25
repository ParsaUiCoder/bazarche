class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.sortOrder,
  });

  final int id;
  final String name;

  /// کلید آیکن (در category_icons.dart).
  final String icon;
  final int sortOrder;

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        icon: json['icon'] as String? ?? 'category',
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      );
}