import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/customer_scan_go/models/cart_item.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/customer_scan_go/models/ticket.dart';
import '../../features/guard_lockdown/models/verification_event.dart';
import '../../features/merchant_owner/models/cash_closure.dart';
import '../../features/merchant_owner/models/merchant_guard.dart';
import '../../features/merchant_owner/models/merchant_settings.dart';
import '../../features/merchant_owner/models/sale_record.dart';
import '../errors/failure.dart';
import '../utils/validators.dart';
import 'qr_signer.dart';

/// Datos in-memory para modo demo. Permite que toda la UI sea funcional sin
/// levantar Supabase ni FastAPI. En producción se reemplaza por repositorios
/// que llamen al `ApiClient`.
class DemoStore extends Notifier<void> {
  @override
  void build() {}

  final QrSigner _signer = QrSigner();
  final Random _rand = Random();
  DateTime _lastDay = DateTime.now();

  double bcvRate = 50.00;
  final List<Product> products = [
    const Product(
      id: 'p0_coca',
      sku: '7590001000',
      barcode: '7590001000',
      name: 'Refresco Coca Cola',
      category: 'Bebidas',
      priceUsd: 2.50,
      stock: 36,
      imageUrl: 'assets/images/productos/pngwing.com (8) 1.png',
    ),
    const Product(
      id: 'p0_doritos',
      sku: '7590000999',
      barcode: '7590000999',
      name: 'Doritos',
      category: 'Snacks',
      priceUsd: 1.50,
      stock: 42,
      imageUrl: 'assets/images/productos/pngwing.com (8) 2.png',
    ),
    const Product(
      id: 'p1',
      sku: '7590001001',
      barcode: '7590001001',
      name: 'Harina P.A.N. 1kg',
      category: 'Abarrotes',
      priceUsd: 1.10,
      stock: 48,
    ),
    const Product(
      id: 'p2',
      sku: '7590001002',
      barcode: '7590001002',
      name: 'Arroz Mary 1kg',
      category: 'Abarrotes',
      priceUsd: 1.25,
      stock: 60,
    ),
    const Product(
      id: 'p3',
      sku: '7590001003',
      barcode: '7590001003',
      name: 'Aceite Mazeite 1L',
      category: 'Abarrotes',
      priceUsd: 3.40,
      stock: 22,
    ),
    const Product(
      id: 'p4',
      sku: '7590001004',
      barcode: '7590001004',
      name: 'Pasta Primor 1kg',
      category: 'Abarrotes',
      priceUsd: 1.05,
      stock: 37,
    ),
    const Product(
      id: 'p5',
      sku: '7590001005',
      barcode: '7590001005',
      name: 'Café Fama de América 500g',
      category: 'Abarrotes',
      priceUsd: 4.20,
      stock: 18,
    ),
    const Product(
      id: 'p6',
      sku: '7590001006',
      barcode: '7590001006',
      name: 'Atún Eveba 170g',
      category: 'Enlatados',
      priceUsd: 1.60,
      stock: 55,
    ),
  ];

  final List<Ticket> tickets = [];
  final List<VerificationEvent> verifications = [];
  final List<SaleRecord> sales = [
    SaleRecord(
      id: 's1',
      customer: 'Cliente Scan&Go',
      totalUsd: 11.20,
      totalVes: 476.00,
      method: 'Pago Móvil BDV',
      createdAt: DateTime.now().subtract(const Duration(minutes: 40)),
    ),
    SaleRecord(
      id: 's2',
      customer: 'Cliente Scan&Go',
      totalUsd: 7.85,
      totalVes: 333.62,
      method: 'Divisas USD',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final List<CashClosure> closures = [
    CashClosure(
      id: 'cc1',
      closedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      totalUsd: 218.45,
      totalVes: 9284.12,
      transactionCount: 34,
      verifiedBy: 'BDV conciliado',
    ),
  ];

  MerchantSettings settings = const MerchantSettings(
    businessName: 'DashPay Market Demo',
    rif: 'J-12345678-9',
    bdvAccount: '01020123456789012345',
    bdvPhone: '0412-1234567',
  );

  final List<MerchantGuard> guards = [
    const MerchantGuard(id: 'g1', name: 'Carlos Guardia', pin: '1234'),
  ];

  void _tick() {
    // Actualiza la tasa cada vez que se "consulta" para que la UI se sienta viva.
    final now = DateTime.now();
    if (now.day != _lastDay.day) _lastDay = now;
    bcvRate = (bcvRate + ((_rand.nextDouble() - 0.45) * 0.08))
        .clamp(35.0, 60.0);
  }

  Product? findByBarcode(String barcode) {
    final needle = barcode.trim();
    for (final p in products) {
      if (p.barcode == needle) return p;
    }
    return null;
  }

  List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(products);
    return products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.sku.toLowerCase().contains(q))
        .toList();
  }

  List<Product> suggestFromRecipe(String rawText) {
    final text = rawText.toLowerCase();
    final suggestions = <Product>[];
    bool containsAny(List<String> needles) =>
        needles.any((n) => text.contains(n));

    if (containsAny(['harina', 'arepa', 'empanada'])) {
      suggestions.addAll(products.where((p) => p.id == 'p1'));
    }
    if (containsAny(['arroz'])) {
      suggestions.addAll(products.where((p) => p.id == 'p2'));
    }
    if (containsAny(['aceite', 'freir'])) {
      suggestions.addAll(products.where((p) => p.id == 'p3'));
    }
    if (containsAny(['pasta', 'espagueti'])) {
      suggestions.addAll(products.where((p) => p.id == 'p4'));
    }
    if (containsAny(['cafe', 'café'])) {
      suggestions.addAll(products.where((p) => p.id == 'p5'));
    }
    if (containsAny(['atun', 'atún'])) {
      suggestions.addAll(products.where((p) => p.id == 'p6'));
    }

    if (suggestions.isEmpty) {
      // Fallback: selecciona 3 productos para demostrar el flujo.
      suggestions.addAll(products.take(3));
    }
    return suggestions.toSet().toList();
  }

  Ticket createTicket({
    required List<CartItem> items,
    required String paymentMethod,
  }) {
    _tick();
    if (items.isEmpty) throw const ValidationFailure('Carrito vacío');
    final subtotalUsd =
        items.fold<double>(0, (sum, item) => sum + item.lineTotalUsd);
    final id = 'tk_${DateTime.now().millisecondsSinceEpoch}';
    final code = 'DP-${1000 + _rand.nextInt(9000)}';
    final issuedAt = DateTime.now();
    final expiresAt = issuedAt.add(const Duration(minutes: 10));

    final qrPayload = _signer.buildPayload(
      ticketId: id,
      code: code,
      totalUsd: subtotalUsd,
      itemCount: items.fold<int>(0, (s, i) => s + i.quantity),
      expiresAt: expiresAt,
    );

    final ticket = Ticket(
      id: id,
      code: code,
      status: TicketStatus.pending,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      bcvRate: bcvRate,
      totalUsd: subtotalUsd,
      totalVes: subtotalUsd * bcvRate,
      paymentMethod: paymentMethod,
      qrPayload: qrPayload,
      items: List.unmodifiable(items),
    );

    tickets.insert(0, ticket);
    sales.insert(
      0,
      SaleRecord(
        id: 'sale_${ticket.id}',
        customer: 'Cliente Scan&Go',
        totalUsd: ticket.totalUsd,
        totalVes: ticket.totalVes,
        method: paymentMethod,
        createdAt: issuedAt,
      ),
    );

    return ticket;
  }

  Ticket refreshQr(String ticketId) {
    _tick();
    final index = tickets.indexWhere((t) => t.id == ticketId);
    if (index == -1) throw const NotFoundFailure('Ticket no encontrado');
    final ticket = tickets[index];
    if (ticket.status != TicketStatus.pending) {
      throw const ValidationFailure('Solo tickets pendientes se pueden refrescar');
    }
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));
    final refreshed = ticket.copyWith(
      expiresAt: expiresAt,
      qrPayload: _signer.buildPayload(
        ticketId: ticket.id,
        code: ticket.code,
        totalUsd: ticket.totalUsd,
        itemCount: ticket.itemCount,
        expiresAt: expiresAt,
      ),
    );
    tickets[index] = refreshed;
    return refreshed;
  }

  VerificationEvent verify(String input, {String? guardName}) {
    final raw = input.trim();
    Ticket? ticket;
    if (raw.contains('|')) {
      ticket = tickets.where((t) => t.qrPayload == raw).firstOrNull;
      if (ticket == null) {
        return _recordVerification(
          valid: false,
          code: raw.split('|').first,
          guardName: guardName,
          reason: 'QR inválido o no reconocido',
        );
      }
      if (!_signer.verify(raw)) {
        return _recordVerification(
          valid: false,
          ticket: ticket,
          guardName: guardName,
          reason: 'Firma criptográfica inválida',
        );
      }
    } else {
      final code = Validators.normalizeTicketCode(raw);
      ticket = tickets.where((t) => t.code == code).firstOrNull;
      if (ticket == null) {
        return _recordVerification(
          valid: false,
          code: code,
          guardName: guardName,
          reason: 'Ticket no existe',
        );
      }
    }

    if (ticket.status == TicketStatus.used) {
      return _recordVerification(
        valid: false,
        ticket: ticket,
        guardName: guardName,
        reason: 'Ticket ya usado',
      );
    }
    if (ticket.isExpired || ticket.status == TicketStatus.expired) {
      _markExpired(ticket.id);
      return _recordVerification(
        valid: false,
        ticket: ticket,
        guardName: guardName,
        reason: 'Ticket expirado',
      );
    }

    final index = tickets.indexWhere((t) => t.id == ticket!.id);
    tickets[index] = ticket.copyWith(
      status: TicketStatus.used,
      usedAt: DateTime.now(),
    );
    return _recordVerification(
      valid: true,
      ticket: tickets[index],
      guardName: guardName,
      reason: 'Salida autorizada',
    );
  }

  void _markExpired(String ticketId) {
    final index = tickets.indexWhere((t) => t.id == ticketId);
    if (index == -1) return;
    tickets[index] = tickets[index].copyWith(status: TicketStatus.expired);
  }

  VerificationEvent _recordVerification({
    required bool valid,
    Ticket? ticket,
    String? code,
    String? guardName,
    required String reason,
  }) {
    final event = VerificationEvent(
      id: 'v_${DateTime.now().microsecondsSinceEpoch}',
      ticketCode: ticket?.code ?? code ?? 'DESCONOCIDO',
      ticketId: ticket?.id,
      itemCount: ticket?.itemCount ?? 0,
      totalUsd: ticket?.totalUsd ?? 0,
      valid: valid,
      reason: reason,
      scannedAt: DateTime.now(),
      guardName: guardName,
    );
    verifications.insert(0, event);
    return event;
  }

  CashClosure closeCashbox() {
    _tick();
    final today = DateTime.now();
    final todaysSales = sales.where((s) =>
        s.createdAt.year == today.year &&
        s.createdAt.month == today.month &&
        s.createdAt.day == today.day);
    final totalUsd = todaysSales.fold<double>(0, (s, r) => s + r.totalUsd);
    final closure = CashClosure(
      id: 'cc_${today.millisecondsSinceEpoch}',
      closedAt: today,
      totalUsd: totalUsd,
      totalVes: totalUsd * bcvRate,
      transactionCount: todaysSales.length,
      verifiedBy: 'BDV conciliado',
    );
    closures.insert(0, closure);
    return closure;
  }

  void upsertProduct(Product product) {
    final index = products.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      products.insert(0, product);
    } else {
      products[index] = product;
    }
  }

  void removeProduct(String id) {
    products.removeWhere((p) => p.id == id);
  }

  void saveSettings(MerchantSettings next) {
    settings = next;
  }

  void upsertGuard(MerchantGuard guard) {
    final index = guards.indexWhere((g) => g.id == guard.id);
    if (index == -1) {
      guards.add(guard);
    } else {
      guards[index] = guard;
    }
  }

  void removeGuard(String id) {
    guards.removeWhere((g) => g.id == id);
  }
}

final demoStoreProvider = NotifierProvider<DemoStore, void>(DemoStore.new);
