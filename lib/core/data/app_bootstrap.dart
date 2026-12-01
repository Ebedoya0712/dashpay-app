import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

class AppBootstrap {
  static Future<void> init() async {
    if (!AppConfig.supabaseConfigured) {
      debugPrint(
        '[DashPay] Supabase no configurado. Ejecutando en modo '
        '${AppConfig.demoMode ? "demo" : "API-only"}.',
      );
      return;
    }

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }
}
