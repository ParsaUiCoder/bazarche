import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../../domain/entities/product_category.dart';
import '../category_icons.dart';
import '../providers/categories_providers.dart';

typedef _CategoryResult = ({String name, String icon});

class AdminCategoriesPage extends ConsumerWidget {
  const AdminCategoriesPage({super.key});

  Future<void> _run(
      BuildContext context,
      WidgetRef ref,
      Future<void> Function() action,
      ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      ref.invalidate(categoryItemsProvider);
      ref.invalidate(productsProvider);
    } on AppFailure catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.message),
          persist: false,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _add(
      BuildContext context,
      WidgetRef ref,
      List<ProductCategory> items,
      ) async {
    final result = await showDialog<_CategoryResult>(
      context: context,
      builder: (_) => const _CategoryDialog(),
    );
    if (result == null || !context.mounted) return;

    final next = items.isEmpty
        ? 1
        : items.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    await _run(
      context,
      ref,
          () => ref
          .read(categoriesRepositoryProvider)
          .create(result.name.trim(), result.icon, sortOrder: next),
    );
  }

  Future<void> _edit(
      BuildContext context,
      WidgetRef ref,
      ProductCategory c,
      ) async {
    final result = await showDialog<_CategoryResult>(
      context: context,
      builder: (_) => _CategoryDialog(initial: c),
    );
    if (result == null || !context.mounted) return;

    await _run(
      context,
      ref,
          () => ref.read(categoriesRepositoryProvider).update(
        c.id,
        oldName: c.name,
        name: result.name.trim(),
        icon: result.icon,
      ),
    );
  }

  Future<void> _delete(
      BuildContext context,
      WidgetRef ref,
      ProductCategory c,
      int productCount,
      ) async {
    if (productCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'این دسته‌بندی کالا دارد. ابتدا کالاها را به دسته‌ی دیگری منتقل کنید.',
          ),
          persist: false,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف دسته‌بندی'),
        content: Text('«${c.name}» حذف شود؟'),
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

    await _run(
      context,
      ref,
          () => ref.read(categoriesRepositoryProvider).delete(c.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('مدیریت دسته‌بندی‌ها')),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    final itemsAsync = ref.watch(categoryItemsProvider);
    final products = ref.watch(productsProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت دسته‌بندی‌ها')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            _add(context, ref, itemsAsync.valueOrNull ?? const []),
        icon: const Icon(Icons.add_rounded),
        label: const Text('دسته‌بندی جدید'),
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(e is AppFailure ? e.message : 'مشکلی پیش آمد.'),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('دسته‌بندی‌ای وجود ندارد.'))
            : ContentWidth(
          maxWidth: 700,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final c = items[i];
              final count =
                  products.where((p) => p.category == c.name).length;

              return Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                      color: theme.colorScheme.outlineVariant),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(
                      categoryIcon(c.icon),
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(c.name),
                  subtitle: Text('${Formatters.digits(count)} کالا'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'ویرایش',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _edit(context, ref, c),
                      ),
                      IconButton(
                        tooltip: 'حذف',
                        icon: Icon(Icons.delete_outline_rounded,
                            color: theme.colorScheme.error),
                        onPressed: () =>
                            _delete(context, ref, c, count),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.initial});

  final ProductCategory? initial;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late String _icon = widget.initial?.icon ?? 'category';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.initial == null ? 'دسته‌بندی جدید' : 'ویرایش دسته‌بندی'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  validator: (v) => Validators.required(v, label: 'نام'),
                  decoration: const InputDecoration(
                    labelText: 'نام دسته‌بندی',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Text('آیکن', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in categoryIcons.entries)
                      InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => setState(() => _icon = e.key),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: e.key == _icon
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            e.value,
                            color: e.key == _icon
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop<_CategoryResult>(
              context,
              (name: _name.text, icon: _icon),
            );
          },
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}