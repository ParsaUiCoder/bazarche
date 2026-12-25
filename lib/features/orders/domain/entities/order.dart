enum OrderStatus {
  pending('در انتظار بررسی'),
  processing('در حال آماده‌سازی'),
  shipped('ارسال شده'),
  delivered('تحویل داده شده'),
  cancelled('لغو شده');

  const OrderStatus(this.label);

  final String label;

  static OrderStatus parse(String value) => OrderStatus.values.firstWhere(
        (s) => s.name == value,
    orElse: () => OrderStatus.pending,
  );
}

class OrderLine {
  const OrderLine({
    required this.id,
    required this.title,
    required this.image,
    required this.unitPrice,
    required this.quantity,
  });

  final int id;
  final String title;
  final String image;
  final double unitPrice;
  final int quantity;

  double get total => unitPrice * quantity;

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String? ?? '',
    image: json['image'] as String? ?? '',
    unitPrice: (json['unit_price'] as num).toDouble(),
    quantity: (json['quantity'] as num).toInt(),
  );
}

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.recipient,
    required this.phone,
    required this.province,
    required this.city,
    required this.address,
    required this.postalCode,
    required this.createdAt,
  });

  final int id;
  final List<OrderLine> items;
  final double total;
  final OrderStatus status;
  final String recipient;
  final String phone;
  final String province;
  final String city;
  final String address;
  final String postalCode;
  final DateTime createdAt;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: (json['id'] as num).toInt(),
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num).toDouble(),
    status: OrderStatus.parse(json['status'] as String? ?? ''),
    recipient: json['recipient'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    province: json['province'] as String? ?? '',
    city: json['city'] as String? ?? '',
    address: json['address'] as String? ?? '',
    postalCode: json['postal_code'] as String? ?? '',
    createdAt: DateTime.parse(json['created_at'] as String),
  );
}