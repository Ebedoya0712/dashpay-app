class SaleRecord {
  const SaleRecord({
    required this.id,
    required this.customer,
    required this.totalUsd,
    required this.totalVes,
    required this.method,
    required this.createdAt,
  });

  final String id;
  final String customer;
  final double totalUsd;
  final double totalVes;
  final String method;
  final DateTime createdAt;
}
