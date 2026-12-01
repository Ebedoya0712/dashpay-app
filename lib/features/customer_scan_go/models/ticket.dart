import 'cart_item.dart';

enum TicketStatus { pending, used, expired, invalid }

class Ticket {
  const Ticket({
    required this.id,
    required this.code,
    required this.status,
    required this.issuedAt,
    required this.expiresAt,
    required this.bcvRate,
    required this.totalUsd,
    required this.totalVes,
    required this.paymentMethod,
    required this.qrPayload,
    required this.items,
    this.usedAt,
  });

  final String id;
  final String code;
  final TicketStatus status;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final double bcvRate;
  final double totalUsd;
  final double totalVes;
  final String paymentMethod;
  final String qrPayload;
  final List<CartItem> items;

  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValidForExit => status == TicketStatus.pending && !isExpired;

  Ticket copyWith({
    String? id,
    String? code,
    TicketStatus? status,
    DateTime? issuedAt,
    DateTime? expiresAt,
    DateTime? usedAt,
    double? bcvRate,
    double? totalUsd,
    double? totalVes,
    String? paymentMethod,
    String? qrPayload,
    List<CartItem>? items,
  }) {
    return Ticket(
      id: id ?? this.id,
      code: code ?? this.code,
      status: status ?? this.status,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      usedAt: usedAt ?? this.usedAt,
      bcvRate: bcvRate ?? this.bcvRate,
      totalUsd: totalUsd ?? this.totalUsd,
      totalVes: totalVes ?? this.totalVes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      qrPayload: qrPayload ?? this.qrPayload,
      items: items ?? this.items,
    );
  }
}
