class CashClosure {
  const CashClosure({
    required this.id,
    required this.closedAt,
    required this.totalUsd,
    required this.totalVes,
    required this.transactionCount,
    required this.verifiedBy,
  });

  final String id;
  final DateTime closedAt;
  final double totalUsd;
  final double totalVes;
  final int transactionCount;
  final String verifiedBy;
}
