import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../../domain/review.dart';
import '../providers/reviews_providers.dart';

typedef _ReviewInput = ({int rating, String comment});

class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 16});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: Colors.amber,
          ),
      ],
    );
  }
}

class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({super.key, required this.product});

  final Product product;

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_ReviewInput>(
      context: context,
      builder: (_) => const _ReviewDialog(),
    );
    if (result == null || !context.mounted) return;

    try {
      await ref
          .read(reviewsRepositoryProvider)
          .add(product.id, result.rating, result.comment);
      ref.invalidate(productReviewsProvider(product.id));
      ref.invalidate(productsProvider);
      if (context.mounted) _toast(context, 'نظر شما ثبت شد.');
    } on AppFailure catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Review r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف نظر'),
        content: const Text('این نظر حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    try {
      await ref.read(reviewsRepositoryProvider).delete(r.id);
      ref.invalidate(productReviewsProvider(product.id));
      ref.invalidate(productsProvider);
    } on AppFailure catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final reviewsAsync = ref.watch(productReviewsProvider(product.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('نظرات کاربران', style: theme.textTheme.titleMedium),
            const Spacer(),
            if (user == null)
              TextButton(
                onPressed: () => context.push(AppRoutes.login),
                child: const Text('برای ثبت نظر وارد شوید'),
              )
            else
              FilledButton.tonalIcon(
                onPressed: () => _add(context, ref),
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('ثبت نظر'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              Formatters.rating(product.rating),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stars(value: product.rating.round(), size: 20),
                Text(
                  'از ${Formatters.digits(product.ratingCount)} نظر',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        reviewsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text(e is AppFailure ? e.message : 'مشکلی پیش آمد.'),
          data: (reviews) {
            if (reviews.isEmpty) {
              return Text(
                'هنوز نظری ثبت نشده است. اولین نفر باشید.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.outline),
              );
            }
            return Column(
              children: [
                for (final r in reviews)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border:
                      Border.all(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor:
                              theme.colorScheme.primaryContainer,
                              child: Text(
                                r.authorName.characters.first,
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(r.authorName,
                                  style: theme.textTheme.titleSmall),
                            ),
                            Text(
                              Formatters.jalali(r.createdAt),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: theme.colorScheme.outline),
                            ),
                            if (user != null &&
                                (user.isAdmin || user.id == r.userId))
                              IconButton(
                                tooltip: 'حذف نظر',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline_rounded,
                                    color: theme.colorScheme.error),
                                onPressed: () => _delete(context, ref, r),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Stars(value: r.rating),
                        if (r.comment.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(r.comment, style: theme.textTheme.bodyMedium),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog();

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _comment = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ثبت نظر'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    onPressed: () => setState(() => _rating = i),
                    icon: Icon(
                      i <= _rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Colors.amber,
                      size: 32,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _comment,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'نظر شما (اختیاری)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop<_ReviewInput>(
            context,
            (rating: _rating, comment: _comment.text),
          ),
          child: const Text('ثبت'),
        ),
      ],
    );
  }
}