class Review {
  const Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.productTitle = '',
  });

  final int id;
  final int productId;
  final String userId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final String productTitle;

  factory Review.fromJson(Map<String, dynamic> json) {
    final name = (json['author_name'] as String?)?.trim() ?? '';
    final product = json['products'] as Map<String, dynamic>?;

    return Review(
      id: (json['id'] as num).toInt(),
      productId: (json['product_id'] as num).toInt(),
      userId: json['user_id'] as String? ?? '',
      authorName: name.isEmpty ? 'کاربر' : name,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      productTitle: product?['title'] as String? ?? '',
    );
  }
}