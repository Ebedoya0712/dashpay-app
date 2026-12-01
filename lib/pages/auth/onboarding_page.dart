import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../routing/app_router.dart';

/// Onboarding flow - referencias:
/// - assets/designs/Onboarding-1.png
/// - assets/designs/Onboarding-2.png
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _entranceController;
  int _index = 0;

  final List<_OnboardingData> _items = const [
    _OnboardingData(
      image: 'assets/images/onboarding/scan-to-pay.png',
      title: 'Compra en tiendas\nsin hacer colas',
      text:
          'Entra a tus mercados y tiendas favoritas, escanea el código de barras de los productos para armar tu carrito digital y paga directo desde la app. ¡Así de fácil!',
    ),
    _OnboardingData(
      image: 'assets/images/onboarding/e-wallet-1.png',
      title: 'Paga al instante con DashCoins',
      text:
          'Olvídate del efectivo y las tarjetas. Recarga tu cuenta de forma simple y paga tus compras directamente con tu saldo digital en segundos',
    ),
    _OnboardingData(
      image: 'assets/images/onboarding/qr-code.png',
      title: 'Verificación al instante',
      text:
          'Tu comprobante digital se verifica al instante en la salida. Un escaneo rápido desde tu teléfono y estarás fuera de la tienda sin hacer filas.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    const storage = FlutterSecureStorage();
    try {
      await storage.write(key: 'seen_onboarding_v1', value: '1');
    } catch (_) {}
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  void _next() {
    if (_index < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    'Omitir',
                    style: context.textSm.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final active = index == _index;
                  return _OnboardingSlide(
                    data: item,
                    animate: active,
                    entrance: _entranceController,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  _OnboardingDots(activeIndex: _index, total: _items.length),
                  24.h,
                  GlassButton(
                    label: _index == _items.length - 1 ? 'Comenzar' : 'Siguiente',
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.data,
    required this.animate,
    required this.entrance,
  });

  final _OnboardingData data;
  final bool animate;
  final AnimationController entrance;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      data.image,
      fit: BoxFit.contain,
      width: double.infinity,
      errorBuilder: (_, _, _) => const SizedBox(
        height: 240,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined,
              color: AppColors.textMuted, size: 56),
        ),
      ),
    );

    Widget imageWidget = image;
    if (animate) {
      imageWidget = FadeTransition(
        opacity: CurvedAnimation(
          parent: entrance,
          curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
        ),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.10),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: entrance,
            curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
          )),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(
              CurvedAnimation(
                parent: entrance,
                curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
              ),
            ),
            child: image,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(),
          Flexible(flex: 6, child: Center(child: imageWidget)),
          28.h,
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: context.text3xl.fontBlack.copyWith(
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
          14.h,
          Text(
            data.text,
            textAlign: TextAlign.center,
            style: context.textBase.copyWith(
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _OnboardingDots extends StatelessWidget {
  const _OnboardingDots({required this.activeIndex, required this.total});

  final int activeIndex;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final active = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: active ? 24 : 8,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1D4ED8) : AppColors.glassBorder,
            borderRadius: BorderRadius.circular(99),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: const Color(0xFF1D4ED8).withValues(alpha: 0.35),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.image,
    required this.title,
    required this.text,
  });

  final String image;
  final String title;
  final String text;
}
