import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/product.dart';

/// وضعیت موجودی کالا برای کاربر.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final IconData icon;
    final Color color;
    final String text;

    if (product.stock > 0) {
      if (product.stock <= 5) {
        icon = Icons.warning_amber_rounded;
        color = Colors.orange;
        text = 'تنها ${Formatters.digits(product.stock)} عدد در انبار باقی مانده';
      } else {
        icon = Icons.check_circle_outline_rounded;
        color = Colors.green;
        text = 'موجود در انبار: ${Formatters.digits(product.stock)} عدد';
      }
    } else if (product.madeToOrder) {
      icon = Icons.precision_manufacturing_outlined;
      color = theme.colorScheme.primary;
      text = 'در انبار موجود نیست؛ با سفارش شما تولید می‌شود '
          '(آماده‌سازی حدود ${Formatters.digits(product.leadDays)} روز کاری)';
    } else {
      icon = Icons.cancel_outlined;
      color = theme.colorScheme.error;
      text = 'ناموجود';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}