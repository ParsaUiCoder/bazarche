import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../categories/presentation/category_icons.dart';
import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../offers/domain/offer_timer.dart';
import '../../../offers/presentation/providers/offer_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../widgets/home_banner.dart';
import '../widgets/offer_countdown.dart';

void _openCatalog(BuildContext context, WidgetRef ref, {String? category}) {
  ref.read(searchQueryProvider.notifier).state = '';
  ref.read(selectedCategoryProvider.notifier).state = category;
  context.push(AppRoutes.products);
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error is AppFailure ? error.message : 'مشکلی پیش آمد.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref.invalidate(productsProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('تلاش مجدد'),
              ),
            ],
          ),
        ),
        data: (_) => const ContentWidth(maxWidth: 1280, child: _HomeBody()),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(offersProvider);
    final popular = ref.watch(popularProvider);
    final timerAsync = ref.watch(offerTimerProvider);
    final timer = timerAsync.valueOrNull;

    final timerReady = !timerAsync.isLoading || timerAsync.hasValue;
    final showOffers =
        timerReady && offers.isNotEmpty && (timer == null || timer.isActive);

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _SearchEntry(onTap: () => _openCatalog(context, ref)),
        ),
        const SizedBox(height: 16),
        const HomeBanner(),
        const SizedBox(height: 16),
        const _Categories(),
        if (showOffers) _OffersSection(offers: offers, timer: timer),
        if (popular.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'پرطرفدارها',
            onSeeAll: () => _openCatalog(context, ref),
          ),
          _ProductsRow(products: popular),
        ],
      ],
    );
  }
}

class _OffersSection extends ConsumerStatefulWidget {
  const _OffersSection({required this.offers, required this.timer});

  final List<Product> offers;
  final OfferTimer? timer;

  @override
  ConsumerState<_OffersSection> createState() => _OffersSectionState();
}

class _OffersSectionState extends ConsumerState<_OffersSection> {
  bool _expired = false;

  @override
  void didUpdateWidget(_OffersSection old) {
    super.didUpdateWidget(old);
    if (old.timer?.endsAt != widget.timer?.endsAt) _expired = false;
  }

  @override
  Widget build(BuildContext context) {
    if (_expired) return const SizedBox.shrink();
    final timer = widget.timer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _SectionHeader(
          title: 'پیشنهاد ویژه',
          trailing: timer == null
              ? null
              : OfferCountdown(
            endsAt: timer.endsAt,
            onExpired: () {
              if (mounted) setState(() => _expired = true);
            },
          ),
          onSeeAll: () => _openCatalog(context, ref),
        ),
        _ProductsRow(products: widget.offers),
      ],
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.colorScheme.outline),
              const SizedBox(width: 10),
              Text(
                'جستجو در ${AppConstants.appName}',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Categories extends ConsumerWidget {
  const _Categories();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(displayCategoriesProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final c in categories)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openCatalog(context, ref, category: c.name),
              child: SizedBox(
                width: 84,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: theme.colorScheme.primary,
                      child: Icon(
                        categoryIcon(c.icon),
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.onSeeAll,
    this.trailing,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
          const Spacer(),
          TextButton(onPressed: onSeeAll, child: const Text('مشاهده همه')),
        ],
      ),
    );
  }
}

class _ProductsRow extends StatelessWidget {
  const _ProductsRow({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: 176,
            child: ProductCard(
              product: product,
              onTap: () => context.push(AppRoutes.productDetails(product.id)),
            ),
          );
        },
      ),
    );
  }
}