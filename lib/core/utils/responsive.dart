import 'package:flutter/material.dart';

/// محتوا را روی صفحه‌های بزرگ (تبلت، وب) وسط‌چین و محدود می‌کند
/// تا کشیده و زشت نشود.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 1100});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// نقطه‌ی شکست مشترک بین صفحه‌ها برای چیدمان دو ستونه.
const double kWideBreakpoint = 800;