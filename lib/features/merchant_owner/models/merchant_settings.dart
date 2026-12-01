class MerchantSettings {
  const MerchantSettings({
    required this.businessName,
    required this.rif,
    required this.bdvAccount,
    required this.bdvPhone,
  });

  final String businessName;
  final String rif;
  final String bdvAccount;
  final String bdvPhone;

  MerchantSettings copyWith({
    String? businessName,
    String? rif,
    String? bdvAccount,
    String? bdvPhone,
  }) {
    return MerchantSettings(
      businessName: businessName ?? this.businessName,
      rif: rif ?? this.rif,
      bdvAccount: bdvAccount ?? this.bdvAccount,
      bdvPhone: bdvPhone ?? this.bdvPhone,
    );
  }
}
