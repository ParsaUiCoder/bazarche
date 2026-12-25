import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class _BannerData {
  const _BannerData(this.title, this.subtitle, this.icon, this.colors,
      {this.image});

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;

  /// آدرس عکس (اختیاری). مثال:
  /// https://poyvjeougctbqjpnziao.supabase.co/storage/v1/object/public/product-images/banner1.jpg
  final String? image;
}

final _banners = [
  _BannerData(
    'ابزار برقی حرفه‌ای',
    'دریل، فرز و اره با تخفیف ویژه',
    Icons.electrical_services_rounded,
    [Color(0xFFF57C00), Color(0xFFFFB74D)],
    image: 'https://poyvjeougctbqjpnziao.supabase.co/storage/v1/object/public/product-images/tools%20workshop.jpg'
  ),
  _BannerData(
    'ابزار دستی و یراق‌آلات',
    'هر آنچه کارگاه شما نیاز دارد',
    Icons.handyman_rounded,
    [Color(0xFF263238), Color(0xFF546E7A)],
    image: 'https://poyvjeougctbqjpnziao.supabase.co/storage/v1/object/public/product-images/tool%20wall.jpg'
  ),
  _BannerData(
    'لوله‌کشی و اتصالات',
    'کیفیت بالا، قیمت مناسب',
    Icons.plumbing_rounded,
    [Color(0xFF00695C), Color(0xFF4DB6AC)],
    image: 'https://poyvjeougctbqjpnziao.supabase.co/storage/v1/object/public/product-images/hardware%20store.jpg'
  ),
];

class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % _banners.length,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final b = _banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: b.colors,
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                          ),
                        ),
                      ),
                      if (b.image != null)
                        CachedNetworkImage(
                          imageUrl: b.image!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.55),
                              Colors.transparent,
                            ],
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                          ),
                        ),
                      ),
                      Positioned(
                        left: -10,
                        bottom: -20,
                        child: Icon(b.icon,
                            size: 150, color: Colors.white.withOpacity(0.18)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              b.subtitle,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: i == _page
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}