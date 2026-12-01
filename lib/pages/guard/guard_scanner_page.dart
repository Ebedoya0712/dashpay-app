import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/guard_lockdown/models/verification_event.dart';
import '../../features/guard_lockdown/providers/guard_controller.dart';

class GuardScannerPage extends ConsumerStatefulWidget {
  const GuardScannerPage({super.key});

  @override
  ConsumerState<GuardScannerPage> createState() =>
      _GuardScannerPageState();
}

class _GuardScannerPageState extends ConsumerState<GuardScannerPage> {
  final MobileScannerController _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  final _pinController = TextEditingController();
  final _manualController = TextEditingController();
  String? _lastRaw;
  DateTime? _lastScanAt;

  @override
  void dispose() {
    _scanner.dispose();
    _pinController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final raw = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (raw == null || raw.isEmpty) return;
    final now = DateTime.now();
    if (_lastRaw == raw &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastRaw = raw;
    _lastScanAt = now;
    await ref.read(guardControllerProvider.notifier).verify(
          raw,
          guardName: ref.read(authControllerProvider).asData?.value?.name,
        );
    final event = ref.read(guardControllerProvider).lastEvent;
    if (event != null) {
      if (event.valid) {
        await HapticFeedback.mediumImpact();
      } else {
        await HapticFeedback.heavyImpact();
      }
    }
  }

  Future<void> _manualVerify() async {
    final code = _manualController.text.trim();
    final error = Validators.ticketCode(code);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await ref.read(guardControllerProvider.notifier).verify(
          code,
          guardName: ref.read(authControllerProvider).asData?.value?.name,
        );
    final event = ref.read(guardControllerProvider).lastEvent;
    if (event != null) {
      await (event.valid
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.heavyImpact());
    }
    _manualController.clear();
  }

  Future<void> _unlock() async {
    final pin = _pinController.text.trim();
    final error = Validators.pin(pin);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final ok = await ref.read(guardControllerProvider.notifier).unlock(pin);
    if (ok) _pinController.clear();
  }

  Future<void> _confirmLock() async {
    final pin = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bloquear salida'),
        content: TextField(
          controller: pin,
          maxLength: 4,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'PIN de guardia'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Bloquear')),
        ],
      ),
    );
    if (ok == true && pin.text.trim().isNotEmpty) {
      ref.read(guardControllerProvider.notifier).lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(guardControllerProvider);

    if (!state.unlocked) {
      return _GuardPinGate(
        controller: _pinController,
        isLoading: state.isUnlocking,
        error: state.error,
        onUnlock: _unlock,
        onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
      );
    }

    final event = state.lastEvent;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Modo Guardia — Lockdown'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: _confirmLock,
            icon: const HeroIcon(HeroIcons.lockClosed),
            tooltip: 'Bloquear',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              height: 260,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  controller: _scanner,
                  onDetect: _onDetect,
                ),
              ),
            ),
          ),
          16.h,
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Código manual (#DP-1234)',
                    ),
                    onSubmitted: (_) => _manualVerify(),
                  ),
                ),
                12.w,
                SizedBox(
                  width: 110,
                  child: GlassButton(
                    label: 'Verificar',
                    expand: false,
                    isLoading: state.isVerifying,
                    onPressed: state.isVerifying ? null : _manualVerify,
                  ),
                ),
              ],
            ),
          ),
          16.h,
          if (event != null) _VerificationBanner(event: event),
          20.h,
          Text('Historial del turno', style: context.textLg.fontBold),
          12.h,
          if (state.history.isEmpty)
            GlassCard(
              child: Text('Aún no hay verificaciones.', style: context.textSm),
            )
          else
            ...state.history.take(20).map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      padding: const EdgeInsets.all(12),
                      accentColor: e.valid
                          ? AppColors.neonWith(0.35)
                          : AppColors.dangerWith(0.45),
                      child: Row(
                        children: [
                          Icon(
                            e.valid ? Icons.check_circle : Icons.cancel,
                            color: e.valid ? AppColors.neon : AppColors.danger,
                          ),
                          12.w,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('#${e.ticketCode}',
                                    style: context.textBase.fontSemibold),
                                Text(
                                  '${e.reason} · ${Formatters.time(e.scannedAt)}',
                                  style: context.textXs.textMuted,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            e.valid ? '${e.itemCount} art.' : 'ALERTA',
                            style: context.textSm.fontBold.copyWith(
                              color: e.valid ? AppColors.neon : AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.event});
  final VerificationEvent event;

  @override
  Widget build(BuildContext context) {
    final valid = event.valid;
    final bg = valid ? AppColors.neon : AppColors.danger;
    final fg = valid ? AppColors.background : Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: bg.withValues(alpha: 0.35), blurRadius: 30)],
      ),
      child: Column(
        children: [
          Icon(valid ? Icons.verified_rounded : Icons.gpp_bad_rounded,
              size: 56, color: fg),
          12.h,
          Text(
            valid ? 'SALIDA AUTORIZADA' : 'ALERTA DE FRAUDE',
            style: context.text2xl.fontBlack.copyWith(color: fg),
            textAlign: TextAlign.center,
          ),
          8.h,
          Text(
            valid
                ? 'Verificar ${event.itemCount} artículos en bolsa'
                : event.reason,
            style: context.textLg.fontBold.copyWith(color: fg),
            textAlign: TextAlign.center,
          ),
          4.h,
          Text('#${event.ticketCode}', style: context.textSm.copyWith(color: fg.withValues(alpha: 0.85))),
        ],
      ),
    );
  }
}

class _GuardPinGate extends StatelessWidget {
  const _GuardPinGate({
    required this.controller,
    required this.isLoading,
    required this.error,
    required this.onUnlock,
    required this.onSignOut,
  });

  final TextEditingController controller;
  final bool isLoading;
  final String? error;
  final VoidCallback onUnlock;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                accentColor: AppColors.neonWith(0.35),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: HeroIcon(HeroIcons.shieldCheck,
                          size: 52, color: AppColors.neon),
                    ),
                    16.h,
                    Text('Modo Guardia Bloqueado',
                        style: context.text2xl.fontBold, textAlign: TextAlign.center),
                    8.h,
                    Text(
                      'Ingresa el PIN para activar el escáner de salida. Esta pantalla es de uso exclusivo de seguridad.',
                      style: context.textSm,
                      textAlign: TextAlign.center,
                    ),
                    20.h,
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      textAlign: TextAlign.center,
                      style: context.text2xl.fontBold,
                      decoration: const InputDecoration(
                        counterText: '',
                        labelText: 'PIN de 4 dígitos',
                      ),
                      onSubmitted: (_) => onUnlock(),
                    ),
                    if (error != null) ...[
                      8.h,
                      Text(error!, style: context.textSm.textDanger, textAlign: TextAlign.center),
                    ],
                    16.h,
                    GlassButton(label: 'Desbloquear', isLoading: isLoading, onPressed: isLoading ? null : onUnlock),
                    8.h,
                    GlassButton(
                      label: 'Cerrar sesión',
                      variant: GlassButtonVariant.ghost,
                      onPressed: onSignOut,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
