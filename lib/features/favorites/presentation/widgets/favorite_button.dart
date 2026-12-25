import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/favorites_providers.dart';

/// دکمه‌ی قلب برای افزودن یا حذف از علاقه‌مندی‌ها.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.productId,
    this.background = true,
  });

  final int productId;
  final bool background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFavorite = ref.watch(isFavoriteProvider(productId));

    return IconButton(
      tooltip: isFavorite ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
      visualDensity: VisualDensity.compact,
      style: background
          ? IconButton.styleFrom(
        backgroundColor: theme.colorScheme.surface.withOpacity(0.85),
      )
          : null,
      onPressed: () => ref.read(favoritesProvider.notifier).toggle(productId),
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFavorite ? theme.colorScheme.error : null,
      ),
    );
  }
}

/// آیکن علاقه‌مندی‌ها برای AppBar (با نشانگر تعداد).
class FavoritesNavButton extends ConsumerWidget {
  const FavoritesNavButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(favoritesProvider.select((ids) => ids.length));

    return IconButton(
      tooltip: 'علاقه‌مندی‌ها',
      onPressed: () => context.push(AppRoutes.favorites),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(Formatters.digits(count)),
        child: const Icon(Icons.favorite_border_rounded),
      ),
    );
  }
}