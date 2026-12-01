import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import 'core/theme/app_theme.dart';
import 'routing/app_router.dart';

class DashPayApp extends ConsumerWidget {
  const DashPayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'DashPay',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      builder: (context, child) => HeroIconTheme(
        style: HeroIconStyle.outline,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
