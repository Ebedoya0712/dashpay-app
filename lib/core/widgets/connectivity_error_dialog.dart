import 'package:flutter/material.dart';

import '../errors/failure.dart';
import '../theme/app_colors.dart';
import '../theme/tailwind_extensions.dart';

class ConnectivityErrorDialog {
  static bool isConnectivityFailure(Object? error) {
    if (error is NetworkFailure) return true;
    if (error is ServerFailure) {
      final status = error.statusCode;
      // 5xx o sin status = servidor caído/inaccesible; 4xx = error de negocio.
      return status == null || status >= 500;
    }
    return error is Failure && error.code == 'supabase_not_configured';
  }

  static Future<void> show(BuildContext context, Object error) {
    final isNetwork = error is NetworkFailure;
    final title = isNetwork ? 'Sin conexión' : 'Servidor no disponible';
    final message = isNetwork
        ? 'No pudimos conectarnos a internet o al servidor. Revisa tu conexión e inténtalo de nuevo.'
        : 'No pudimos comunicarnos con el servidor en este momento. Inténtalo de nuevo en unos segundos.';
    final icon = isNetwork ? Icons.wifi_off_rounded : Icons.cloud_off_rounded;

    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF121A14),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.danger, size: 34),
                ),
                16.h,
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textXl.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                10.h,
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.textSm.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                    height: 1.45,
                  ),
                ),
                20.h,
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.neon,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Entendido',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
