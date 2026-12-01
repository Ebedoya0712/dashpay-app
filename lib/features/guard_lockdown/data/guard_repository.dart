import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/config/app_config.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/errors/failure.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_repository.dart';
import '../models/verification_event.dart';

final guardRepositoryProvider = Provider<GuardRepository>((ref) {
  return GuardRepository(
    api: ref.watch(apiClientProvider),
    demo: ref.watch(demoStoreProvider.notifier),
  );
});

class GuardRepository {
  GuardRepository({required this.api, required this.demo});

  final ApiClient api;
  final DemoStore demo;

  Future<bool> unlockWithPin(String pin) async {
    if (api.isDemo) {
      final match = demo.guards.any((g) => g.pin == pin) ||
          pin == AppConfig.demoGuardPin;
      if (!match) throw const AuthFailure('PIN incorrecto');
      return true;
    }
    final json = await api.postMap(ApiEndpoints.guardUnlock, body: {'pin': pin});
    return json['ok'] == true || json['unlocked'] == true;
  }

  Future<VerificationEvent> verify(String raw, {String? guardName}) async {
    if (api.isDemo) return demo.verify(raw, guardName: guardName);
    final json = await api.postMap(ApiEndpoints.guardVerify, body: {
      'payload': raw,
      'guard_name': guardName,
    });
    return VerificationEvent(
      id: json['id']?.toString() ?? 'v',
      ticketCode: (json['ticket_code'] ?? json['code'] ?? raw).toString(),
      ticketId: json['ticket_id']?.toString(),
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      totalUsd: (json['total_usd'] as num?)?.toDouble() ?? 0,
      valid: json['valid'] == true || json['status'] == 'valid',
      reason: (json['reason'] ?? json['message'] ?? '').toString(),
      scannedAt: DateTime.tryParse(json['scanned_at']?.toString() ?? '') ??
          DateTime.now(),
      guardName: guardName,
    );
  }

  Future<List<VerificationEvent>> history() async {
    if (api.isDemo) return List.unmodifiable(demo.verifications);
    final items = await api.getList(ApiEndpoints.guardVerifications);
    return items
        .map((j) => VerificationEvent(
              id: j['id'].toString(),
              ticketCode: (j['ticket_code'] ?? j['code'] ?? '').toString(),
              ticketId: j['ticket_id']?.toString(),
              itemCount: (j['item_count'] as num?)?.toInt() ?? 0,
              totalUsd: (j['total_usd'] as num?)?.toDouble() ?? 0,
              valid: j['valid'] == true,
              reason: (j['reason'] ?? '').toString(),
              scannedAt:
                  DateTime.tryParse(j['scanned_at']?.toString() ?? '') ??
                      DateTime.now(),
              guardName: j['guard_name']?.toString(),
            ))
        .toList();
  }
}
