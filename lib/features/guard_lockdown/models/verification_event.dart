class VerificationEvent {
  const VerificationEvent({
    required this.id,
    required this.ticketCode,
    required this.itemCount,
    required this.totalUsd,
    required this.valid,
    required this.reason,
    required this.scannedAt,
    this.ticketId,
    this.guardName,
  });

  final String id;
  final String ticketCode;
  final String? ticketId;
  final int itemCount;
  final double totalUsd;
  final bool valid;
  final String reason;
  final DateTime scannedAt;
  final String? guardName;
}
