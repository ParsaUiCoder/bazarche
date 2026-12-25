import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';

/// شمارش معکوس تا [endsAt]؛ با پایان، [onExpired] یک بار صدا زده می‌شود.
class OfferCountdown extends StatefulWidget {
  const OfferCountdown({super.key, required this.endsAt, this.onExpired});

  final DateTime endsAt;
  final VoidCallback? onExpired;

  @override
  State<OfferCountdown> createState() => _OfferCountdownState();
}

class _OfferCountdownState extends State<OfferCountdown> {
  Timer? _timer;
  late Duration _left = _remaining();

  Duration _remaining() {
    final d = widget.endsAt.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _remaining();
      setState(() => _left = left);
      if (left == Duration.zero) {
        _timer?.cancel();
        widget.onExpired?.call();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(OfferCountdown old) {
    super.didUpdateWidget(old);
    if (old.endsAt != widget.endsAt) {
      _left = _remaining();
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // زمان همیشه چپ‌به‌راست: ساعت : دقیقه : ثانیه
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Box(_left.inHours),
          const _Colon(),
          _Box(_left.inMinutes % 60),
          const _Colon(),
          _Box(_left.inSeconds % 60),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box(this.value);

  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        Formatters.digits(value.toString().padLeft(2, '0')),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 3),
    child: Text(':', style: TextStyle(fontWeight: FontWeight.bold)),
  );
}