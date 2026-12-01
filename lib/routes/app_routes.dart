/// Rutas centralizadas de DashPay.
abstract final class AppRoutes {
  // Auth
  static const String login = '/login';
  static const String roleRouter = '/role-router';

  // Customer
  static const String storeEntry = '/customer/store-entry';
  static const String barcodeScanner = '/customer/barcode-scanner';
  static const String aiRecipeScanner = '/customer/ai-recipe-scanner';
  static const String cartCheckout = '/customer/cart-checkout';
  static const String qrTicket = '/customer/qr-ticket';

  // Merchant
  static const String dashboard = '/merchant/dashboard';
  static const String inventory = '/merchant/inventory';
  static const String productForm = '/merchant/product-form';
  static const String salesHistory = '/merchant/sales-history';
  static const String cashClosures = '/merchant/cash-closures';
  static const String merchantSettings = '/merchant/settings';

  // Guard
  static const String guardScanner = '/guard/scanner';
  static const String guardScanResult = '/guard/scan-result';
  static const String guardShiftLogs = '/guard/shift-logs';
}
