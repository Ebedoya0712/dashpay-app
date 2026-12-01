import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_repository.dart';
import '../../customer_scan_go/models/product.dart';
import '../models/cash_closure.dart';
import '../models/merchant_guard.dart';
import '../models/merchant_settings.dart';
import '../models/sale_record.dart';

final merchantRepositoryProvider = Provider<MerchantRepository>((ref) {
  return MerchantRepository(
    api: ref.watch(apiClientProvider),
    demo: ref.watch(demoStoreProvider.notifier),
  );
});

class MerchantDashboardData {
  const MerchantDashboardData({
    required this.todaySalesUsd,
    required this.todaySalesVes,
    required this.bcvRate,
    required this.ticketCount,
    required this.lowStockCount,
  });

  final double todaySalesUsd;
  final double todaySalesVes;
  final double bcvRate;
  final int ticketCount;
  final int lowStockCount;
}

class MerchantRepository {
  MerchantRepository({required this.api, required this.demo});

  final ApiClient api;
  final DemoStore demo;

  Future<MerchantDashboardData> fetchDashboard() async {
    if (api.isDemo) {
      final now = DateTime.now();
      final todays = demo.sales.where((s) =>
          s.createdAt.year == now.year &&
          s.createdAt.month == now.month &&
          s.createdAt.day == now.day);
      final usd = todays.fold<double>(0, (s, r) => s + r.totalUsd);
      return MerchantDashboardData(
        todaySalesUsd: usd,
        todaySalesVes: usd * demo.bcvRate,
        bcvRate: demo.bcvRate,
        ticketCount: todays.length,
        lowStockCount: demo.products.where((p) => p.isLowStock).length,
      );
    }
    final json = await api.getMap(ApiEndpoints.merchantDashboard);
    double d(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
    int i(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    return MerchantDashboardData(
      todaySalesUsd: d(json['today_sales_usd']),
      todaySalesVes: d(json['today_sales_ves']),
      bcvRate: d(json['bcv_rate']),
      ticketCount: i(json['ticket_count']),
      lowStockCount: i(json['low_stock_count']),
    );
  }

  Future<List<Product>> fetchProducts() async {
    if (api.isDemo) return List.unmodifiable(demo.products);
    final items = await api.getList(ApiEndpoints.merchantProducts);
    return items.map(Product.fromJson).toList();
  }

  Future<void> saveProduct(Product product) async {
    if (api.isDemo) {
      demo.upsertProduct(product);
      return;
    }
    if (product.id.isEmpty) {
      await api.postMap(ApiEndpoints.merchantProducts, body: product.toJson());
    } else {
      await api.putMap(
        ApiEndpoints.merchantProduct(product.id),
        body: product.toJson(),
      );
    }
  }

  Future<void> deleteProduct(String id) async {
    if (api.isDemo) {
      demo.removeProduct(id);
      return;
    }
    await api.deleteMap(ApiEndpoints.merchantProduct(id));
  }

  Future<List<SaleRecord>> fetchSales() async {
    if (api.isDemo) return List.unmodifiable(demo.sales);
    final items = await api.getList(ApiEndpoints.merchantSales);
    return items
        .map((j) => SaleRecord(
              id: j['id'].toString(),
              customer: (j['customer'] ?? 'Cliente').toString(),
              totalUsd: (j['total_usd'] as num?)?.toDouble() ?? 0,
              totalVes: (j['total_ves'] as num?)?.toDouble() ?? 0,
              method: (j['method'] ?? j['payment_method'] ?? '-').toString(),
              createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ??
                  DateTime.now(),
            ))
        .toList();
  }

  Future<List<CashClosure>> fetchClosures() async {
    if (api.isDemo) return List.unmodifiable(demo.closures);
    final items = await api.getList(ApiEndpoints.merchantCashClosures);
    return items
        .map((j) => CashClosure(
              id: j['id'].toString(),
              closedAt: DateTime.tryParse(j['closed_at']?.toString() ?? '') ??
                  DateTime.now(),
              totalUsd: (j['total_usd'] as num?)?.toDouble() ?? 0,
              totalVes: (j['total_ves'] as num?)?.toDouble() ?? 0,
              transactionCount: (j['transaction_count'] as num?)?.toInt() ?? 0,
              verifiedBy: (j['verified_by'] ?? 'BDV').toString(),
            ))
        .toList();
  }

  Future<CashClosure> closeCashbox() async {
    if (api.isDemo) return demo.closeCashbox();
    final json = await api.postMap(ApiEndpoints.merchantCashClosures);
    return CashClosure(
      id: json['id'].toString(),
      closedAt: DateTime.tryParse(json['closed_at']?.toString() ?? '') ??
          DateTime.now(),
      totalUsd: (json['total_usd'] as num?)?.toDouble() ?? 0,
      totalVes: (json['total_ves'] as num?)?.toDouble() ?? 0,
      transactionCount: (json['transaction_count'] as num?)?.toInt() ?? 0,
      verifiedBy: (json['verified_by'] ?? 'BDV').toString(),
    );
  }

  Future<MerchantSettings> fetchSettings() async {
    if (api.isDemo) return demo.settings;
    final json = await api.getMap(ApiEndpoints.merchantSettings);
    final rawSettings = json['settings'];
    final extra = rawSettings is Map ? rawSettings : const <String, dynamic>{};
    return MerchantSettings(
      businessName: (json['business_name'] ?? '').toString(),
      rif: (json['rif'] ?? '').toString(),
      bdvAccount:
          (json['bdv_account_number'] ?? json['bdv_account'] ?? '').toString(),
      bdvPhone:
          (extra['payout_phone'] ?? extra['business_phone'] ?? json['bdv_phone'] ?? '')
              .toString(),
    );
  }

  Future<void> saveSettings(MerchantSettings settings) async {
    if (api.isDemo) {
      demo.saveSettings(settings);
      return;
    }
    await api.patchMap(ApiEndpoints.merchantSettings, body: {
      'business_name': settings.businessName,
      'bdv_account_number': settings.bdvAccount,
      'settings': {
        'payout_phone': settings.bdvPhone,
      },
    });
  }

  Future<List<MerchantGuard>> fetchGuards() async {
    if (api.isDemo) return List.unmodifiable(demo.guards);
    final items = await api.getList(ApiEndpoints.merchantGuards);
    return items
        .where((j) => j['role'] == null || j['role'] == 'guard')
        .map((j) => MerchantGuard(
              id: j['id'].toString(),
              name: (j['name'] ?? j['full_name'] ?? '').toString(),
              pin: (j['pin'] ?? '').toString(),
            ))
        .toList();
  }

  Future<void> saveGuard(MerchantGuard guard) async {
    if (api.isDemo) {
      demo.upsertGuard(guard);
      return;
    }
    if (guard.id.isEmpty) {
      await api.postMap(ApiEndpoints.merchantGuards, body: {
        'name': guard.name,
        'pin': guard.pin,
      });
    } else {
      await api.putMap(ApiEndpoints.merchantGuard(guard.id), body: {
        'name': guard.name,
        'pin': guard.pin,
      });
    }
  }

  Future<void> deleteGuard(String id) async {
    if (api.isDemo) {
      demo.removeGuard(id);
      return;
    }
    await api.deleteMap(ApiEndpoints.merchantGuard(id));
  }
}
