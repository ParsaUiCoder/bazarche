import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/availability_badge.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../cart/presentation/widgets/cart_button.dart';
import '../../../cart/presentation/widgets/quantity_stepper.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../reviews/presentation/widgets/reviews_section.dart';
import '../../domain/entities/product.dart';
import '../providers/products_providers.dart';
import '../widgets/product_card.dart';

class ProductDetailsPage extends ConsumerWidget {
  const ProductDetailsPage({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cached = ref.watch(cachedProductProvider(productId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('جزئیات محصول'),
        actions: [
          FavoriteButton(productId: productId, background: false),
          const CartButton(),
        ],
      ),
      body: cached != null
          ? _Content(product: cached)
          : _FallbackLoader(productId: productId),
    );
  }
}

class _FallbackLoader extends ConsumerWidget {
  const _FallbackLoader({required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productByIdProvider(productId));

    return productAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _Message(
        icon: Icons.error_outline_rounded,
        text: error is AppFailure ? error.message : 'مشکلی پیش آمد.',
        actionLabel: 'تلاش مجدد',
        onAction: () => ref.invalidate(productsProvider),
      ),
      data: (product) => product == null
          ? const _Message(
        icon: Icons.search_off_rounded,
        text: 'این محصول پیدا نشد.',
      )
          : _Content(product: product),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kWideBreakpoint;

        final top = wide
            ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Gallery(product: product, height: 440)),
            const SizedBox(width: 24),
            Expanded(child: _ProductInfo(product: product)),
          ],
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Gallery(product: product, height: 320),
            const SizedBox(height: 16),
            _ProductInfo(product: product),
          ],
        );

        final body = ContentWidth(
          maxWidth: 1100,
          child: Padding(
            padding: EdgeInsets.all(wide ? 24 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                top,
                const SizedBox(height: 24),
                _Specs(product: product),
                const SizedBox(height: 24),
                ReviewsSection(product: product),
              ],
            ),
          ),
        );

        return Column(
          children: [
            Expanded(child: SingleChildScrollView(child: body)),
            _BottomBar(product: product),
          ],
        );
      },
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.product, required this.height});

  final Product product;
  final double height;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final images =
    product.images.isEmpty ? [product.imageUrl] : product.images;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: widget.height,
            width: double.infinity,
            color: Colors.white,
            child: PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final image = CachedNetworkImage(
                  imageUrl: images[i],
                  fit: BoxFit.contain,
                  placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator()),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: theme.colorScheme.outline,
                  ),
                );
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: i == 0
                      ? Hero(tag: productHeroTag(product.id), child: image)
                      : image,
                );
              },
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < images.length; i++)
                GestureDetector(
                  onTap: () => _controller.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  ),
                  child: Container(
                    width: 56,
                    height: 56,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: i == _index ? 2 : 1,
                        color: i == _index
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: images[i],
                      fit: BoxFit.contain,
                      errorWidget: (_, __, ___) =>
                      const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(
          label: Text(product.category),
          visualDensity: VisualDensity.compact,
          side: BorderSide.none,
          backgroundColor: theme.colorScheme.secondaryContainer,
        ),
        const SizedBox(height: 12),
        Text(
          product.title,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
            const SizedBox(width: 4),
            Text(
              Formatters.rating(product.rating),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(width: 8),
            Text(
              '(${Formatters.digits(product.ratingCount)} نظر)',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (product.hasDiscount)
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${Formatters.digits(product.discountPercent)}٪ تخفیف',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onError,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                Formatters.price(product.price),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
        const SizedBox(height: 4),
        Text(
          Formatters.price(product.finalPrice),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        AvailabilityBadge(product: product),
        const SizedBox(height: 20),
        Text('توضیحات', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.7,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Specs extends StatelessWidget {
  const _Specs({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (product.specs.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final entries = product.specs.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('مشخصات فنی', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                for (var i = 0; i < entries.length; i++)
                  Container(
                    width: double.infinity,
                    color: i.isEven
                        ? theme.colorScheme.surfaceContainerLow
                        : null,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            entries[i].key,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entries[i].value,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.product});

  final Product product;

  void _toast(BuildContext context, String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: action,
          persist: false,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final quantity = ref.watch(cartQuantityProvider(product.id));
    final cart = ref.read(cartProvider.notifier);
    final canBuy = product.isAvailable;
    final addLabel = !canBuy
        ? 'ناموجود'
        : (product.stock == 0 ? 'سفارش تولید' : 'افزودن به سبد');

    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 1100,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'قیمت',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                    Text(
                      Formatters.price(product.finalPrice),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: quantity == 0
                      ? FilledButton.icon(
                    onPressed: !canBuy
                        ? null
                        : () {
                      cart.add(product);
                      _toast(
                        context,
                        'به سبد خرید اضافه شد',
                        action: SnackBarAction(
                          label: 'مشاهده سبد',
                          onPressed: () =>
                              context.push(AppRoutes.cart),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: Text(addLabel),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  )
                      : Row(
                    children: [
                      QuantityStepper(
                        quantity: quantity,
                        onIncrement: () {
                          if (quantity >= product.maxQuantity) {
                            _toast(context,
                                'بیش از موجودی انبار قابل سفارش نیست.');
                          } else {
                            cart.increment(product.id);
                          }
                        },
                        onDecrement: () => cart.decrement(product.id),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push(AppRoutes.cart),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: const Text('مشاهده سبد'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}