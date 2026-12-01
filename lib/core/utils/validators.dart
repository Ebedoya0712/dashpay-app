import '../errors/failure.dart';

abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');
  static final RegExp _bdvAccount = RegExp(r'^\d{20}$');
  static final RegExp _rif = RegExp(r'^[JGVEP]-?\d{7,9}-?\d?$', caseSensitive: false);
  static final RegExp _ticketCode = RegExp(r'^#?DP-\d{4}$', caseSensitive: false);
  static final RegExp _phone = RegExp(r'^[0-9+\-\s()]{7,20}$');
  static final RegExp _document = RegExp(r'^[VE]-?\d{6,10}$', caseSensitive: false);

  static String? requiredField(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu correo';
    if (!_email.hasMatch(value.trim())) return 'Correo inválido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (value.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  static String? phone(String? value, {String message = 'Teléfono inválido'}) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu teléfono';
    if (!_phone.hasMatch(value.trim())) return message;
    return null;
  }

  static String? document(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu cédula o documento';
    final v = value.trim().toUpperCase().replaceAll('-', '');
    if (!_document.hasMatch(v)) return 'Usa formato V o E, ej: V30325784';
    return null;
  }

  static String normalizeDocument(String value) =>
      value.trim().toUpperCase().replaceAll('-', '');

  static String? bdvAccount(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa la cuenta BDV';
    if (!_bdvAccount.hasMatch(value.replaceAll(RegExp(r'\s'), ''))) {
      return 'La cuenta BDV debe tener 20 dígitos';
    }
    return null;
  }

  static String? rif(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa el RIF';
    if (!_rif.hasMatch(value.trim().toUpperCase())) {
      return 'Formato: J-12345678-9';
    }
    return null;
  }

  static String? pin(String? value, {int length = 4}) {
    if (value == null || value.isEmpty) return 'Ingresa el PIN';
    if (value.length != length || int.tryParse(value) == null) {
      return 'El PIN debe tener $length dígitos';
    }
    return null;
  }

  static String? ticketCode(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa el código del ticket';
    if (!_ticketCode.hasMatch(value.trim().toUpperCase())) {
      return 'Formato: #DP-1234';
    }
    return null;
  }

  static String normalizeTicketCode(String value) =>
      value.trim().toUpperCase().replaceFirst(RegExp(r'^#'), '');

  static String requireBdvAccount(String? value) {
    final error = bdvAccount(value);
    if (error != null) throw ValidationFailure(error);
    return value!.replaceAll(RegExp(r'\s'), '');
  }
}
