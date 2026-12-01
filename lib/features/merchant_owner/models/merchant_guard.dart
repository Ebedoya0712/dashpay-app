class MerchantGuard {
  const MerchantGuard({
    required this.id,
    required this.name,
    required this.pin,
  });

  final String id;
  final String name;
  final String pin;

  MerchantGuard copyWith({String? id, String? name, String? pin}) {
    return MerchantGuard(
      id: id ?? this.id,
      name: name ?? this.name,
      pin: pin ?? this.pin,
    );
  }
}
