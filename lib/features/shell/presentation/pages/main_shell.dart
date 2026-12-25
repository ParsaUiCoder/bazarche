import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/curved_nav_bar.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../favorites/presentation/pages/favorites_page.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

/// تب فعال نوار پایین: ۰ خانه، ۱ علاقه‌مندی‌ها، ۲ سبد، ۳ حساب، ۴ تنظیمات.
final shellTabProvider = StateProvider<int>((ref) => 0);

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final cartCount = ref.watch(cartCountProvider);
    final favCount = ref.watch(favoritesProvider.select((ids) => ids.length));

    ref.listen(currentUserProvider, (_, next) {
      if (next == null) ref.read(shellTabProvider.notifier).state = 0;
    });

    var index = ref.watch(shellTabProvider);
    if (index == 3 && user == null) index = 0;

    const pages = <Widget>[
      HomePage(),
      FavoritesPage(),
      CartPage(),
      ProfilePage(),
      SettingsPage(),
    ];

    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(shellTabProvider.notifier).state = 0;
      },
      child: Scaffold(
        body: pages[index],
        bottomNavigationBar: CurvedNavBar(
          currentIndex: index,
          items: [
            const NavItemData(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: 'خانه',
            ),
            NavItemData(
              icon: Icons.favorite_border_rounded,
              selectedIcon: Icons.favorite_rounded,
              label: 'علاقه‌مندی‌ها',
              badge: favCount,
            ),
            NavItemData(
              icon: Icons.shopping_cart_outlined,
              selectedIcon: Icons.shopping_cart_rounded,
              label: 'سبد خرید',
              badge: cartCount,
            ),
            NavItemData(
              icon: user == null
                  ? Icons.person_outline_rounded
                  : Icons.person_rounded,
              selectedIcon: Icons.person_rounded,
              label: user == null ? 'ورود' : 'حساب کاربری',
            ),
            const NavItemData(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings_rounded,
              label: 'تنظیمات',
            ),
          ],
          onSelected: (i) {
            if (i == 3 && user == null) {
              context.push(AppRoutes.login);
              return;
            }
            ref.read(shellTabProvider.notifier).state = i;
          },
        ),
      ),
    );
  }
}