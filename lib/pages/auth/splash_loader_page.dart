import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_loader.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../routing/app_router.dart';

/// Loader inicial de DashPay.
class SplashLoaderPage extends ConsumerStatefulWidget {
  const SplashLoaderPage({super.key});

  @override
  ConsumerState<SplashLoaderPage> createState() => _SplashLoaderPageState();
}

class _SplashLoaderPageState extends ConsumerState<SplashLoaderPage> {
  static const _storage = FlutterSecureStorage();
  static const _seenKey = 'seen_onboarding_v1';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), _goNext);
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    final user = ref.read(authControllerProvider).asData?.value;
    if (user != null) {
      context.go(homeRouteFor(user.role));
      return;
    }
    try {
      final seen = await _storage.read(key: _seenKey);
      if (!mounted) return;
      context.go(seen == '1' ? AppRoutes.login : AppRoutes.onboarding);
    } catch (_) {
      if (!mounted) return;
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: AppLoader(size: 128)),
    );
  }
}
