import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../home/presentation/widgets/offer_countdown.dart';
import '../providers/offer_providers.dart';

class AdminOfferPage extends ConsumerStatefulWidget {
  const AdminOfferPage({super.key});

  @override
  ConsumerState<AdminOfferPage> createState() => _AdminOfferPageState();
}

class _AdminOfferPageState extends ConsumerState<AdminOfferPage> {
  final _hours = TextEditingController(text: '24');
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  String _format(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${Formatters.jalali(d)} ساعت ${Formatters.digits('$h:$m')}';
  }

  Future<void> _save({bool? enabled, DateTime? endsAt}) async {
    final current = ref.read(offerTimerProvider).valueOrNull;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref.read(offerRepositoryProvider).save(
        enabled: enabled ?? current?.enabled ?? true,
        endsAt: endsAt ??
            current?.endsAt ??
            DateTime.now().add(const Duration(hours: 24)),
      );
      ref.invalidate(offerTimerProvider);
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _start() {
    final h = int.tryParse(Formatters.toEnglishDigits(_hours.text.trim()));
    if (h == null || h < 1 || h > 720) {
      setState(() => _error = 'مدت باید بین ۱ تا ۷۲۰ ساعت باشد.');
      return;
    }
    _save(endsAt: DateTime.now().add(Duration(hours: h)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('پیشنهاد ویژه')),
        body: const Center(child: Text('دسترسی به این بخش مجاز نیست.')),
      );
    }

    final timer = ref.watch(offerTimerProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیم پیشنهاد ویژه')),
      body: ContentWidth(
        maxWidth: 560,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('نمایش بخش پیشنهاد ویژه'),
              subtitle: const Text(
                'محصولات دارای تخفیف در صفحه‌ی اصلی نمایش داده می‌شوند.',
              ),
              value: timer?.enabled ?? true,
              onChanged: _saving ? null : (v) => _save(enabled: v),
            ),
            const Divider(height: 32),
            Text('وضعیت فعلی', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (timer == null)
              const Text('زمان‌بندی ثبت نشده است.')
            else ...[
              Text('پایان: ${_format(timer.endsAt)}'),
              const SizedBox(height: 8),
              if (timer.endsAt.isAfter(DateTime.now()))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OfferCountdown(endsAt: timer.endsAt),
                )
              else
                Text(
                  'زمان پیشنهاد به پایان رسیده است.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
            const Divider(height: 32),
            Text('شروع دوباره‌ی شمارش', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final h in const [6, 12, 24, 72, 168])
                  ActionChip(
                    label: Text('${Formatters.digits(h)} ساعت'),
                    onPressed: () => setState(() => _hours.text = '$h'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hours,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'مدت (ساعت)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _start,
              icon: const Icon(Icons.timer_outlined),
              label: const Text('شروع شمارش از همین الان'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}