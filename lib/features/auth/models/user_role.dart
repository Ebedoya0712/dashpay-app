enum UserRole {
  owner,
  guard,
  customer;

  static UserRole? fromRaw(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'owner':
      case 'merchant':
      case 'merchant_owner':
        return UserRole.owner;
      case 'guard':
      case 'security':
        return UserRole.guard;
      case 'customer':
      case 'scan_and_go':
      case 'client':
        return UserRole.customer;
      default:
        return null;
    }
  }

  String get label {
    switch (this) {
      case UserRole.owner:
        return 'Dueño';
      case UserRole.guard:
        return 'Guardia';
      case UserRole.customer:
        return 'Cliente';
    }
  }
}
