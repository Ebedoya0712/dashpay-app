import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../routing/app_router.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';

class QrTicketPage extends ConsumerStatefulWidget {
  const QrTicketPage({super.key});

  @override
  ConsumerState<QrTicketPage> createState() => _QrTicketPageState();
}

class _QrTicketPageState extends ConsumerState<QrTicketPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final ticket = cart.lastTicket;

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HeroIcon(HeroIcons.qrCode,
                    size: 40, color: AppColors.textMuted),
                12.h,
                Text('No hay ticket activo', style: context.textLg.fontBold),
                16.h,
                GlassButton(
                  label: 'Volver a comprar',
                  expand: false,
                  onPressed: () => context.go(AppRoutes.customer),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final expired = ticket.isExpired;
    final countdown = Formatters.countdown(ticket.expiresAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket QR Verde'),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const HeroIcon(HeroIcons.arrowLeft),
          onPressed: () => context.go(AppRoutes.customer),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            accentColor:
                expired ? AppColors.dangerWith(0.5) : AppColors.neonWith(0.7),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                NeonBadge(
                  label: expired ? 'TICKET EXPIRADO' : 'LISTO PARA SALIDA',
                  color: expired ? AppColors.danger : AppColors.neon,
                  filled: true,
                ),
                16.h,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: QrImageView(
                    data: ticket.qrPayload,
                    size: 220,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF0B0F17),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF0B0F17),
                    ),
                  ),
                ),
                16.h,
                Text('#${ticket.code}',
                    style: context.text3xl.fontBlack.textNeon),
                4.h,
                Text(
                  expired
                      ? 'El QR expiró. Refresca para generar uno nuevo.'
                      : 'Muestra este QR al guardia en la salida',
                  style: context.textSm,
                  textAlign: TextAlign.center,
                ),
                16.h,
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                        label: 'Artículos',
                        value: '${ticket.itemCount}',
                      ),
                    ),
                    12.w,
                    Expanded(
                      child: _InfoTile(
                        label: 'Expira en',
                        value: countdown,
                        valueColor:
                            expired ? AppColors.danger : AppColors.neon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          16.h,
          GlassCard(
            child: Column(
              children: [
                _Row(label: 'Total USD', value: Formatters.usd(ticket.totalUsd)),
                10.h,
                _Row(label: 'Total VES', value: Formatters.ves(ticket.totalVes)),
                10.h,
                _Row(label: 'Tasa BCV', value: Formatters.rate(ticket.bcvRate)),
                10.h,
                _Row(label: 'Pago', value: ticket.paymentMethod),
                10.h,
                _Row(label: 'Emitido', value: Formatters.dateTime(ticket.issuedAt)),
              ],
            ),
          ),
          16.h,
          if (expired)
            GlassButton(
              label: 'Refrescar QR dinámico',
              icon: const HeroIcon(HeroIcons.arrowPath,
                  size: 18, color: AppColors.background),
              onPressed: () =>
                  ref.read(cartControllerProvider.notifier).refreshLastTicketQr(),
            ),
          12.h,
          GlassButton(
            label: 'Nueva compra',
            variant: GlassButtonVariant.outlined,
            icon: const HeroIcon(HeroIcons.shoppingCart, size: 18),
            onPressed: () => context.go(AppRoutes.customer),
          ),
          24.h,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.glassTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Text(label, style: context.textXs.textMuted),
          4.h,
          Text(
            value,
            style: context.textXl.fontBold.copyWith(
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: context.textSm.textMuted),
        const Spacer(),
        Text(value, style: context.textSm.fontSemibold),
      ],
    );
  }
}
