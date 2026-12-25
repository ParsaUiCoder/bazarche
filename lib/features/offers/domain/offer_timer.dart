class OfferTimer {
  const OfferTimer({required this.enabled, required this.endsAt});

  final bool enabled;
  final DateTime endsAt;

  bool get isActive => enabled && endsAt.isAfter(DateTime.now());

  factory OfferTimer.fromJson(Map<String, dynamic> json) => OfferTimer(
    enabled: json['enabled'] as bool? ?? true,
    endsAt: DateTime.parse(json['ends_at'] as String).toLocal(),
  );
}