import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../providers/auth_providers.dart';

/// آیکن حساب کاربری برای AppBar: بدون ورود ← صفحه‌ی ورود، با ورود ← پروفایل.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return IconButton(
      tooltip: user == null ? 'ورود / ثبت‌نام' : 'حساب کاربری',
      onPressed: () =>
          context.push(user == null ? AppRoutes.login : AppRoutes.profile),
      icon: Icon(
        user == null ? Icons.person_outline_rounded : Icons.person_rounded,
      ),
    );
  }
}