import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/orders_repository.dart';
import '../providers/orders_providers.dart';

const _provinces = [
  'آذربایجان شرقی', 'آذربایجان غربی', 'اردبیل', 'اصفهان', 'البرز', 'ایلام',
  'بوشهر', 'تهران', 'چهارمحال و بختیاری', 'خراسان جنوبی', 'خراسان رضوی',
  'خراسان شمالی', 'خوزستان', 'زنجان', 'سمنان', 'سیستان و بلوچستان', 'فارس',
  'قزوین', 'قم', 'کردستان', 'کرمان', 'کرمانشاه', 'کهگیلویه و بویراحمد',
  'گلستان', 'گیلان', 'لرستان', 'مازندران', 'مرکزی', 'هرمزگان', 'همدان', 'یزد',
];

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _postal = TextEditingController();
  String? _province;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _address, _postal]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final items = ref.read(cartProvider);
    if (items.isEmpty) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    try {
      await ref.read(ordersRepositoryProvider).place(
        items,
        ShippingInfo(
          recipient: _name.text.trim(),
          phone: Formatters.toEnglishDigits(_phone.text.trim()),
          province: _province!,
          city: _city.text.trim(),
          address: _address.text.trim(),
          postalCode: Formatters.toEnglishDigits(_postal.text.trim()),
        ),
      );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(myOrdersProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('سفارش شما ثبت شد.')),
      );
      router.go(AppRoutes.orders);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);

    if (items.isEmpty && !_saving) {
      return Scaffold(
        appBar: AppBar(title: const Text('ثبت سفارش')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('سبد خالی است؛ رفتن به فروشگاه'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('ثبت سفارش')),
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
                  Text('اطلاعات تحویل', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.required(v, label: 'نام گیرنده'),
                    decoration: const InputDecoration(
                      labelText: 'نام و نام خانوادگی گیرنده',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final t = Formatters.toEnglishDigits((v ?? '').trim());
                      if (t.isEmpty) return 'شماره موبایل را وارد کنید.';
                      if (!RegExp(r'^09\d{9}$').hasMatch(t)) {
                        return 'شماره موبایل معتبر نیست (مثل 09123456789).';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'شماره موبایل',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _province,
                    isExpanded: true,
                    items: [
                      for (final p in _provinces)
                        DropdownMenuItem(value: p, child: Text(p)),
                    ],
                    onChanged: (v) => setState(() => _province = v),
                    validator: (v) => v == null ? 'استان را انتخاب کنید.' : null,
                    decoration: const InputDecoration(
                      labelText: 'استان',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _city,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.required(v, label: 'شهر'),
                    decoration: const InputDecoration(
                      labelText: 'شهر',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address,
                    maxLines: 3,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.length < 10) return 'نشانی کامل را وارد کنید.';
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'نشانی کامل',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _postal,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    validator: (v) {
                      final t = Formatters.toEnglishDigits((v ?? '').trim());
                      if (!RegExp(r'^\d{10}$').hasMatch(t)) {
                        return 'کدپستی باید ۱۰ رقم باشد.';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'کدپستی',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border:
                      Border.all(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'جمع کل (${Formatters.digits(ref.watch(cartCountProvider))} کالا)',
                        ),
                        const Spacer(),
                        Text(
                          Formatters.price(total),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: _saving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('ثبت سفارش'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'پرداخت آنلاین در این نسخه فعال نیست؛ سفارش با وضعیت «در انتظار بررسی» ثبت می‌شود.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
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