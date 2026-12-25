import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/order.dart';

/// کارت سفارش. اگر [onStatusChanged] داده شود، منوی تغییر وضعیت (ادمین) دارد.
class OrderTile extends StatelessWidget {
  const OrderTile({
    super.key,
    required this.order,
    this.onStatusChanged,
    this.showCustomer = false,
  });

  final Order order;
  final ValueChanged<OrderStatus>? onStatusChanged;
  final bool showCustomer;

  Color _statusColor(ColorScheme c) {
    switch (order.status) {
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return c.error;
      case OrderStatus.shipped:
        return c.primary;
      case OrderStatus.processing:
        return Colors.orange;
      case OrderStatus.pending:
        return c.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _statusColor(theme.colorScheme);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          children: [
            Text('سفارش ${Formatters.digits(order.id)}',
                style: theme.textTheme.titleSmall),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                order.status.label,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${Formatters.jalali(order.createdAt)} • '
              '${Formatters.digits(order.itemCount)} کالا • '
              '${Formatters.price(order.total)}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      line.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('× ${Formatters.digits(line.quantity)}'),
                  const SizedBox(width: 12),
                  Text(Formatters.price(line.total)),
                ],
              ),
            ),
          const Divider(height: 24),
          if (showCustomer) ...[
            Text('گیرنده: ${order.recipient}'),
            Text('تلفن: ${Formatters.digits(order.phone)}'),
          ],
          Text('${order.province}، ${order.city}'),
          Text(order.address),
          if (order.postalCode.isNotEmpty)
            Text('کدپستی: ${Formatters.digits(order.postalCode)}'),
          if (onStatusChanged != null) ...[
            const SizedBox(height: 12),
            PopupMenuButton<OrderStatus>(
              initialValue: order.status,
              onSelected: onStatusChanged,
              itemBuilder: (_) => [
                for (final s in OrderStatus.values)
                  PopupMenuItem(value: s, child: Text(s.label)),
              ],
              child: const Chip(
                avatar: Icon(Icons.edit_outlined, size: 18),
                label: Text('تغییر وضعیت'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}