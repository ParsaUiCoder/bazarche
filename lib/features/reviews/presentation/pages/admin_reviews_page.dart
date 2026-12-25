import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../providers/reviews_providers.dart';
import '../widgets/reviews_section.dart';

class AdminReviewsPage extends ConsumerWidget {
  const AdminReviewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('نظرات کاربران')),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    final async = ref.watch(allReviewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('نظرات کاربران')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(e is AppFailure ? e.message : 'مشکلی پیش آمد.')),
        data: (reviews) => reviews.isEmpty
            ? const Center(child: Text('نظری ثبت نشده است.'))
            : RefreshIndicator(
          onRefresh: () => ref.refresh(allReviewsProvider.future),
          child: ContentWidth(
            maxWidth: 800,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final r = reviews[i];
                return Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                        color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () => context
                              .push(AppRoutes.productDetails(r.productId)),
                          child: Text(
                            r.productTitle.isEmpty
                                ? 'کالا ${Formatters.digits(r.productId)}'
                                : r.productTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Stars(value: r.rating),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${r.authorName} • ${Formatters.jalali(r.createdAt)}',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(
                                    color: theme.colorScheme.outline),
                              ),
                            ),
                            IconButton(
                              tooltip: 'حذف نظر',
                              icon: Icon(Icons.delete_outline_rounded,
                                  color: theme.colorScheme.error),
                              onPressed: () async {
                                final messenger =
                                ScaffoldMessenger.of(context);
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('حذف نظر'),
                                    content:
                                    const Text('این نظر حذف شود؟'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('انصراف'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('حذف'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok != true) return;
                                try {
                                  await ref
                                      .read(reviewsRepositoryProvider)
                                      .delete(r.id);
                                  ref.invalidate(allReviewsProvider);
                                  ref.invalidate(productsProvider);
                                } on AppFailure catch (e) {
                                  messenger.showSnackBar(SnackBar(
                                    content: Text(e.message),
                                    persist: false,
                                    duration: const Duration(seconds: 3),
                                  ));
                                }
                              },
                            ),
                          ],
                        ),
                        if (r.comment.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(r.comment),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}