import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/models/user_role.dart';
import '../features/auth/providers/auth_controller.dart';
import '../pages/auth/hola_page.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/merchant_register_loader_page.dart';
import '../pages/auth/merchant_register_page.dart';
import '../pages/auth/onboarding_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/auth/splash_loader_page.dart';
import '../pages/customer/customer_shell_page.dart';
import '../pages/customer/merchant_detail_page.dart';
import '../pages/customer/qr_ticket_page.dart';
import '../pages/guard/guard_scanner_page.dart';
import '../pages/merchant/merchant_shell_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String registerMerchantLoading = '/register/merchant/loading';
  static const String registerMerchant = '/register/merchant';
  static const String hola = '/hola';
  static const String customer = '/customer';
  static const String customerMerchant = '/customer/merchant';
  static const String customerTicket = '/customer/ticket';
  static const String merchant = '/merchant';
  static const String guard = '/guard';
}

String homeRouteFor(UserRole role) {
  switch (role) {
    case UserRole.customer:
      return AppRoutes.customer;
    case UserRole.owner:
      return AppRoutes.merchant;
    case UserRole.guard:
      return AppRoutes.guard;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(authControllerProvider).asData?.value;
      final location = state.matchedLocation;
      final onSplash = location == AppRoutes.splash;
      final onOnboarding = location == AppRoutes.onboarding;
      final loggingIn = location == AppRoutes.login;
      final registering = location == AppRoutes.register;
      final registeringMerchant = location == AppRoutes.registerMerchant;
      final registeringMerchantLoading = location == AppRoutes.registerMerchantLoading;

      if (onSplash || registeringMerchantLoading) return null;

      // Onboarding is first-run only. If user is here, allow it; once seen,
      // Splash sends to login. Also prevent logged-in users from going back.
      if (onOnboarding) return user == null ? null : homeRouteFor(user.role);

      if (user == null) {
        return (loggingIn || registering || registeringMerchant) ? null : AppRoutes.login;
      }

      final home = homeRouteFor(user.role);

      if (loggingIn || registering || registeringMerchant) return home;

      if (location == AppRoutes.hola) {
        return user.role == UserRole.customer ? AppRoutes.customer : null;
      }

      // Allow role areas after confirmation; otherwise keep normal role guard.
      final allowedCustomer = location.startsWith(AppRoutes.customer);
      final allowedOwner = location.startsWith(AppRoutes.merchant);
      final allowedGuard = location == AppRoutes.guard;
      final inRoleArea = allowedCustomer || allowedOwner || allowedGuard;
      if (!inRoleArea) return home;

      if (user.role == UserRole.customer &&
          !location.startsWith(AppRoutes.customer)) {
        return home;
      }
      if (user.role == UserRole.owner &&
          !location.startsWith(AppRoutes.merchant)) {
        return home;
      }
      if (user.role == UserRole.guard && location != AppRoutes.guard) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashLoaderPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.registerMerchantLoading,
        builder: (context, state) => const MerchantRegisterLoaderPage(),
      ),
      GoRoute(
        path: AppRoutes.registerMerchant,
        builder: (context, state) => const MerchantRegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.hola,
        builder: (context, state) => const HolaPage(),
      ),
      GoRoute(
        path: AppRoutes.customer,
        builder: (context, state) => const CustomerShellPage(),
        routes: [
          GoRoute(
            path: 'merchant',
            builder: (context, state) => MerchantDetailPage(
              merchantName: state.uri.queryParameters['name'] ?? 'Comercio',
            ),
          ),
          GoRoute(
            path: 'ticket',
            builder: (context, state) => const QrTicketPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.merchant,
        builder: (context, state) => const MerchantShellPage(),
      ),
      GoRoute(
        path: AppRoutes.guard,
        builder: (context, state) => const GuardScannerPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text(state.error.toString())),
    ),
  );
});

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    _ref.listen(authControllerProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;
}
