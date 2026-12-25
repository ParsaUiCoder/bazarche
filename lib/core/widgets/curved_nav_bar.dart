import 'package:flutter/material.dart';

import '../utils/formatters.dart';

class NavItemData {
  const NavItemData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badge;
}

/// نوار ناوبری پایین با فرورفتگی منحنی و دایره‌ی متحرک روی آیتم فعال.
class CurvedNavBar extends StatelessWidget {
  const CurvedNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<NavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const double _topY = 22;
  static const double _barHeight = 62;
  static const double _circle = 50;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final barColor = scheme.surfaceContainer;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cell = w / items.length;
                double centerOf(int i) =>
                    rtl ? w - (i + 0.5) * cell : (i + 0.5) * cell;

                return SizedBox(
                  height: _topY + _barHeight,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: centerOf(currentIndex)),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    builder: (context, cx, _) {
                      final selected = items[currentIndex];

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _BarPainter(
                                cx: cx,
                                topY: _topY,
                                color: barColor,
                              ),
                            ),
                          ),
                          for (var i = 0; i < items.length; i++)
                            Positioned(
                              left: centerOf(i) - cell / 2,
                              width: cell,
                              top: _topY,
                              bottom: 0,
                              child: _NavCell(
                                data: items[i],
                                selected: i == currentIndex,
                                onTap: () => onSelected(i),
                              ),
                            ),
                          Positioned(
                            left: cx - _circle / 2,
                            top: _topY + 4 - _circle / 2,
                            width: _circle,
                            height: _circle,
                            child: IgnorePointer(
                              child: Material(
                                color: scheme.primary,
                                shape: const CircleBorder(),
                                elevation: 4,
                                child: Center(
                                  child: _BadgeIcon(
                                    icon: selected.selectedIcon,
                                    badge: selected.badge,
                                    color: scheme.onPrimary,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
            Container(height: bottomInset, color: barColor),
          ],
        ),
      ),
    );
  }
}

class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkResponse(
      onTap: onTap,
      containedInkWell: false,
      child: selected
          ? Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      )
          : Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _BadgeIcon(
            icon: data.icon,
            badge: data.badge,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({
    required this.icon,
    required this.badge,
    required this.color,
    this.size = 24,
  });

  final IconData icon;
  final int badge;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: badge > 0,
      label: Text(Formatters.digits(badge)),
      child: Icon(icon, color: color, size: size),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.cx, required this.topY, required this.color});

  final double cx;
  final double topY;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const depth = 34.0;
    const half = 36.0;
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, topY)
      ..lineTo(cx - half, topY)
      ..cubicTo(cx - half * 0.55, topY, cx - half * 0.6, topY + depth, cx,
          topY + depth)
      ..cubicTo(cx + half * 0.6, topY + depth, cx + half * 0.55, topY,
          cx + half, topY)
      ..lineTo(w, topY)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawShadow(path, Colors.black, 6, false);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.cx != cx || old.color != color;
}