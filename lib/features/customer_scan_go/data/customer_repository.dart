import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/errors/failure.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_repository.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/ticket.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(
    api: ref.watch(apiClientProvider),
    demo: ref.watch(demoStoreProvider.notifier),
  );
});

class CustomerRepository {
  CustomerRepository({required this.api, required this.demo});

  final ApiClient api;
  final DemoStore demo;

  Future<Product> fetchByBarcode(String barcode) async {
    if (api.isDemo) {
      final product = demo.findByBarcode(barcode);
      if (product == null) {
        throw const NotFoundFailure('Producto no encontrado para ese código');
      }
      return product;
    }
    final json = await api.getMap('${ApiEndpoints.productsByBarcode}/$barcode');
    return Product.fromJson(json);
  }

  Future<List<Product>> search(String query) async {
    if (api.isDemo) return demo.search(query);
    final items = await api.getList(
      ApiEndpoints.productsSearch,
      query: {'q': query},
    );
    return items.map(Product.fromJson).toList();
  }

  Future<double> getBcvRate() async {
    if (api.isDemo) return demo.bcvRate;
    final json = await api.getMap(ApiEndpoints.bcvRate);
    final raw = json['rate'] ?? json['bcv_rate'] ?? json['usd_ves'];
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '') ?? demo.bcvRate;
  }

  Future<List<Product>> scanRecipe({String? text, String? imagePath}) async {
    if (api.isDemo) {
      return demo.suggestFromRecipe(text ?? imagePath ?? '');
    }
    final form = FormData.fromMap({
      if (text != null && text.isNotEmpty) 'text': text,
      if (imagePath != null)
        'image': await MultipartFile.fromFile(imagePath),
    });
    final response = await api.dio.post<dynamic>(
      ApiEndpoints.recipeScan,
      data: form,
    );
    final payload = response.data;
    final items = payload is Map && payload['products'] is List
        ? payload['products'] as List
        : payload is List
            ? payload
            : const [];
    return items
        .whereType<Map>()
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Ticket> checkout({
    required List<CartItem> items,
    required String paymentMethod,
  }) async {
    if (api.isDemo) {
      return demo.createTicket(items: items, paymentMethod: paymentMethod);
    }
    final json = await api.postMap(ApiEndpoints.checkout, body: {
      'payment_method': paymentMethod,
      'items': items
          .map((item) => {
                'product_id': item.product.id,
                'barcode': item.product.barcode,
                'quantity': item.quantity,
              })
          .toList(),
    });
    return _ticketFromApi(json, items: items, paymentMethod: paymentMethod);
  }

  Future<Ticket> refreshQr(Ticket ticket) async {
    if (api.isDemo) return demo.refreshQr(ticket.id);
    final json = await api.postMap(ApiEndpoints.refreshTicketQr(ticket.id));
    return _ticketFromApi(
      json,
      items: ticket.items,
      paymentMethod: ticket.paymentMethod,
      fallback: ticket,
    );
  }

  Ticket _ticketFromApi(
    Map<String, dynamic> json, {
    required List<CartItem> items,
    required String paymentMethod,
    Ticket? fallback,
  }) {
    double toDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    DateTime toDate(dynamic value) {
      if (value is DateTime) return value;
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    final statusRaw = json['status']?.toString().toLowerCase();
    final status = switch (statusRaw) {
      'used' => TicketStatus.used,
      'expired' => TicketStatus.expired,
      'invalid' => TicketStatus.invalid,
      _ => TicketStatus.pending,
    };

    return Ticket(
      id: json['id']?.toString() ?? fallback?.id ?? '',
      code: (json['code'] ?? json['ticket_code'] ?? fallback?.code ?? 'DP-0000')
          .toString(),
      status: status,
      issuedAt: toDate(json['issued_at'] ?? fallback?.issuedAt),
      expiresAt: toDate(json['expires_at'] ?? fallback?.expiresAt),
      usedAt: json['used_at'] != null ? toDate(json['used_at']) : fallback?.usedAt,
      bcvRate: toDouble(json['bcv_rate'] ?? fallback?.bcvRate),
      totalUsd: toDouble(json['total_usd'] ?? fallback?.totalUsd),
      totalVes: toDouble(json['total_ves'] ?? fallback?.totalVes),
      paymentMethod:
          json['payment_method']?.toString() ?? paymentMethod,
      qrPayload:
          (json['qr_payload'] ?? json['qr'] ?? fallback?.qrPayload ?? '').toString(),
      items: items,
    );
  }
}
