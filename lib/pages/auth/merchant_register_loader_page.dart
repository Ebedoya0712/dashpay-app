import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_loader.dart';
import '../../routing/app_router.dart';

class MerchantRegisterLoaderPage extends StatefulWidget {
  const MerchantRegisterLoaderPage({super.key});

  @override
  State<MerchantRegisterLoaderPage> createState() =>
      _MerchantRegisterLoaderPageState();
}

class _MerchantRegisterLoaderPageState
    extends State<MerchantRegisterLoaderPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      context.go(AppRoutes.registerMerchant);
    });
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
