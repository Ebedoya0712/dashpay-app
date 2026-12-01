/// Contrato de rutas esperado por la API FastAPI de DashPay.
abstract final class ApiEndpoints {
  static const String productsByBarcode = '/products/barcode';
  static const String productsSearch = '/products/search';
  static const String recipeScan = '/ai/recipe-scan';
  static const String bcvRate = '/exchange-rates/bcv';

  static const String checkout = '/checkout';
  static String refreshTicketQr(String id) => '/tickets/$id/refresh-qr';

  static const String merchantDashboard = '/merchants/me/dashboard';
  static const String merchantProducts = '/merchant/products';
  static String merchantProduct(String id) => '/merchant/products/$id';
  static const String merchantSales = '/merchant/sales';
  static const String merchantCashClosures = '/merchant/cash-closures';
  static const String merchantSettings = '/merchants/me';
  static const String merchantGuards = '/merchants/me/staff';
  static String merchantGuard(String id) => '/merchant/guards/$id';

  static const String guardUnlock = '/guard/unlock';
  static const String guardVerify = '/guard/verify';
  static const String guardVerifications = '/guard/verifications';
}
