import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../../core/network/app_failure.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/providers/products_providers.dart';

/// [productId] خالی = محصول جدید، پر = ویرایش.
class AdminProductFormPage extends ConsumerStatefulWidget {
  const AdminProductFormPage({super.key, this.productId});

  final int? productId;

  @override
  ConsumerState<AdminProductFormPage> createState() =>
      _AdminProductFormPageState();
}

class _AdminProductFormPageState extends ConsumerState<AdminProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _price = TextEditingController();
  final _discount = TextEditingController(text: '0');
  final _stock = TextEditingController(text: '0');
  final _leadDays = TextEditingController(text: '7');
  final _category = TextEditingController();
  final _image = TextEditingController();
  final _description = TextEditingController();

  Product? _existing;
  bool _loaded = false;
  bool _saving = false;
  bool _madeToOrder = false;
  String? _error;

  bool get _isEdit => widget.productId != null;

  @override
  void dispose() {
    for (final c in [
      _title, _price, _discount, _stock, _leadDays, _category, _image,
      _description
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Product p) {
    _existing = p;
    _title.text = p.title;
    _price.text = p.price.round().toString();
    _discount.text = p.discountPercent.toString();
    _stock.text = p.stock.toString();
    _leadDays.text = p.leadDays.toString();
    _madeToOrder = p.madeToOrder;
    _category.text = p.category;
    _image.text = p.imageUrl;
    _description.text = p.description;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final old = _existing;
    final image = _image.text.trim();
    final product = Product(
      id: old?.id ?? 0,
      title: _title.text.trim(),
      price: double.parse(_price.text.trim()),
      description: _description.text.trim(),
      category: _category.text.trim(),
      imageUrl: image,
      rating: old?.rating ?? 0,
      ratingCount: old?.ratingCount ?? 0,
      discountPercent: int.parse(_discount.text.trim()),
      images: [
        if (image.isNotEmpty) image,
        ...(old != null && old.images.length > 1
            ? old.images.sublist(1)
            : const <String>[]),
      ],
      specs: old?.specs ?? const {},
      stock: int.parse(_stock.text.trim()),
      madeToOrder: _madeToOrder,
      leadDays: int.parse(_leadDays.text.trim()),
    );

    try {
      final repo = ref.read(productsRepositoryProvider);
      if (_isEdit) {
        await repo.update(product);
      } else {
        await repo.create(product);
      }
      ref.invalidate(productsProvider);
      if (mounted) context.pop();
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _number(String? v, {required String label}) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return '$label را وارد کنید.';
    final n = double.tryParse(text);
    if (n == null || n < 0) return '$label معتبر نیست.';
    return null;
  }

  String? _wholeNumber(String? v, {required String label}) {
    final n = int.tryParse((v ?? '').trim());
    if (n == null || n < 0) return '$label باید عدد صحیح و حداقل ۰ باشد.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    if (_isEdit && !_loaded) {
      final products = ref.watch(productsProvider).valueOrNull;
      if (products == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('ویرایش محصول')),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      for (final p in products) {
        if (p.id == widget.productId) _fill(p);
      }
      _loaded = true;
    }

    if (_isEdit && _existing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('ویرایش محصول')),
        body: const Center(child: Text('این محصول پیدا نشد.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'ویرایش محصول' : 'محصول جدید')),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 640,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _title,
                    validator: (v) => Validators.required(v, label: 'عنوان'),
                    decoration: const InputDecoration(
                      labelText: 'عنوان',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    validator: (v) => _number(v, label: 'قیمت'),
                    decoration: const InputDecoration(
                      labelText: 'قیمت (تومان)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _discount,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 0 || n > 90) {
                        return 'عددی بین ۰ تا ۹۰ وارد کنید.';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'درصد تخفیف',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    validator: (v) => _wholeNumber(v, label: 'تعداد موجودی'),
                    decoration: const InputDecoration(
                      labelText: 'تعداد موجود در انبار',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تولید پس از سفارش'),
                    subtitle: const Text(
                      'با نبود موجودی هم می‌شود سفارش داد و کالا بعد از سفارش تولید می‌شود.',
                    ),
                    value: _madeToOrder,
                    onChanged: (v) => setState(() => _madeToOrder = v),
                  ),
                  if (_madeToOrder) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _leadDays,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      validator: (v) =>
                          _wholeNumber(v, label: 'مدت آماده‌سازی'),
                      decoration: const InputDecoration(
                        labelText: 'مدت آماده‌سازی (روز کاری)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Builder(builder: (context) {
                    final names = ref.watch(categoryNamesProvider);
                    final current = _category.text.trim();
                    final options = [
                      ...names,
                      if (current.isNotEmpty && !names.contains(current))
                        current,
                    ];
                    return DropdownButtonFormField<String>(
                      value: current.isEmpty ? null : current,
                      isExpanded: true,
                      items: [
                        for (final n in options)
                          DropdownMenuItem(value: n, child: Text(n)),
                      ],
                      onChanged: (v) =>
                          setState(() => _category.text = v ?? ''),
                      validator: (v) =>
                      v == null ? 'دسته‌بندی را انتخاب کنید.' : null,
                      decoration: const InputDecoration(
                        labelText: 'دسته‌بندی',
                        border: OutlineInputBorder(),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _image,
                    keyboardType: TextInputType.url,
                    textDirection: TextDirection.ltr,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return 'آدرس تصویر را وارد کنید.';
                      if (!t.startsWith('http')) return 'آدرس معتبر نیست.';
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'آدرس تصویر (URL)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'توضیحات',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _saving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('ذخیره'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}