import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../pages/auth/login_page.dart';
import '../pages/auth/role_router_page.dart';
import '../pages/customer/ai_recipe_scanner_page.dart';
import '../pages/customer/barcode_scanner_page.dart';
import '../pages/customer/cart_checkout_page.dart';
import '../pages/customer/qr_ticket_page.dart';
import '../pages/customer/store_entry_page.dart';
import '../pages/guard/guard_scan_result_page.dart';
import '../pages/guard/guard_scanner_page.dart';
import '../pages/guard/guard_shift_logs_page.dart';
import '../pages/merchant/cash_closures_page.dart';
import '../pages/merchant/dashboard_page.dart';
import '../pages/merchant/inventory_page.dart';
import '../pages/merchant/merchant_settings_page.dart';
import '../pages/merchant/product_form_page.dart';
import '../pages/merchant/sales_history_page.dart';
import 'app_routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.login,
      builder: (BuildContext context, GoRouterState state) =>
          const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.roleRouter,
      builder: (BuildContext context, GoRouterState state) =>
          const RoleRouterPage(),
    ),

    // Customer
    GoRoute(
      path: AppRoutes.storeEntry,
      builder: (BuildContext context, GoRouterState state) =>
          const StoreEntryPage(),
    ),
    GoRoute(
      path: AppRoutes.barcodeScanner,
      builder: (BuildContext context, GoRouterState state) =>
          const BarcodeScannerPage(),
    ),
    GoRoute(
      path: AppRoutes.aiRecipeScanner,
      builder: (BuildContext context, GoRouterState state) =>
          const AiRecipeScannerPage(),
    ),
    GoRoute(
      path: AppRoutes.cartCheckout,
      builder: (BuildContext context, GoRouterState state) =>
          const CartCheckoutPage(),
    ),
    GoRoute(
      path: AppRoutes.qrTicket,
      builder: (BuildContext context, GoRouterState state) =>
          const QrTicketPage(),
    ),

    // Merchant
    GoRoute(
      path: AppRoutes.dashboard,
      builder: (BuildContext context, GoRouterState state) =>
          const DashboardPage(),
    ),
    GoRoute(
      path: AppRoutes.inventory,
      builder: (BuildContext context, GoRouterState state) =>
          const InventoryPage(),
    ),
    GoRoute(
      path: AppRoutes.productForm,
      builder: (BuildContext context, GoRouterState state) =>
          const ProductFormPage(),
    ),
    GoRoute(
      path: AppRoutes.salesHistory,
      builder: (BuildContext context, GoRouterState state) =>
          const SalesHistoryPage(),
    ),
    GoRoute(
      path: AppRoutes.cashClosures,
      builder: (BuildContext context, GoRouterState state) =>
          const CashClosuresPage(),
    ),
    GoRoute(
      path: AppRoutes.merchantSettings,
      builder: (BuildContext context, GoRouterState state) =>
          const MerchantSettingsPage(),
    ),

    // Guard
    GoRoute(
      path: AppRoutes.guardScanner,
      builder: (BuildContext context, GoRouterState state) =>
          const GuardScannerPage(),
    ),
    GoRoute(
      path: AppRoutes.guardScanResult,
      builder: (BuildContext context, GoRouterState state) =>
          const GuardScanResultPage(),
    ),
    GoRoute(
      path: AppRoutes.guardShiftLogs,
      builder: (BuildContext context, GoRouterState state) =>
          const GuardShiftLogsPage(),
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) => Scaffold(
    body: Center(
      child: Text('Ruta no encontrada: ${state.uri}'),
    ),
  ),
);
