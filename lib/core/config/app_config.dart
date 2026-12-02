import 'package:flutter/foundation.dart';

/// Configuración de la app inyectada en tiempo de compilación.
///
/// Ejemplo:
/// ```bash
/// flutter run --dart-define=DEMO_MODE=false \
///   --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ... \
///   --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
/// ```
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://lfmvxthknfiluopvrick.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_J-jPz1JWgb0DG3jlRrQkTA_GbzcAipo',
  );

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  /// En modo demo la app funciona sin backend: productos, tickets y
  /// verificaciones viven en memoria (`DemoStore`).
  static const bool demoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  static const String demoGuardPin = String.fromEnvironment(
    'DEMO_GUARD_PIN',
    defaultValue: '1234',
  );

  /// Solo se usa para firmar los QR del modo demo.
  /// En producción la firma SIEMPRE la genera FastAPI con una llave privada.
  static const String demoQrSecret = String.fromEnvironment(
    'DEMO_QR_SECRET',
    defaultValue: 'dashpay-demo-secret-change-me',
  );

  static bool get supabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
