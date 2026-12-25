class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.ratingCount,
    this.discountPercent = 0,
    this.images = const [],
    this.specs = const {},
    this.stock = 0,
    this.madeToOrder = false,
    this.leadDays = 7,
  });

  final int id;
  final String title;

  /// قیمت اصلی (قبل از تخفیف).
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int ratingCount;
  final int discountPercent;
  final List<String> images;
  final Map<String, String> specs;

  /// تعداد موجود در انبار.
  final int stock;

  /// اگر true باشد، با نبود موجودی هم می‌شود سفارش داد (تولید پس از سفارش).
  final bool madeToOrder;

  /// مدت آماده‌سازی کالای سفارشی (روز کاری).
  final int leadDays;

  bool get hasDiscount => discountPercent > 0;

  double get finalPrice => hasDiscount
      ? (price * (100 - discountPercent) / 100).roundToDouble()
      : price;

  bool get isAvailable => stock > 0 || madeToOrder;

  /// حداکثر تعداد قابل سفارش در یک خرید.
  int get maxQuantity => madeToOrder ? 99 : stock;
}