import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../config/app_config.dart';

/// Firmador HMAC usado SOLO para el modo demo local.
/// En producción el QR lo firma FastAPI con una llave privada en servidor.
class QrSigner {
  QrSigner({String? secret}) : _secret = secret ?? AppConfig.demoQrSecret;

  final String _secret;

  String buildPayload({
    required String ticketId,
    required String code,
    required double totalUsd,
    required int itemCount,
    required DateTime expiresAt,
  }) {
    final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
    final totalCents = (totalUsd * 100).round();
    final base = '$code|$ticketId|$totalCents|$itemCount|$exp';
    final sig = _sign(base);
    return '$base|$sig';
  }

  bool verify(String payload) {
    final parts = payload.split('|');
    if (parts.length != 6) return false;
    final base = parts.sublist(0, 5).join('|');
    final sig = parts[5];
    return _sign(base) == sig;
  }

  String _sign(String base) {
    final hmac = Hmac(sha256, utf8.encode(_secret));
    final digest = hmac.convert(utf8.encode(base));
    return digest.toString().substring(0, 24);
  }
}
