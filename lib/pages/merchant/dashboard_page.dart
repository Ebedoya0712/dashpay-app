import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/merchant_owner/data/merchant_repository.dart';

final merchantDashboardProvider =
    FutureProvider.autoDispose<MerchantDashboardData>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchDashboard();
});

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(merchantDashboardProvider);
    final user = ref.watch(authControllerProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del dueño'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
            icon: const HeroIcon(HeroIcons.arrowRightStartOnRectangle),
            tooltip: 'Salir',
          ),
        ],
      ),
      body: dashboard.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.neon),
        ),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.refresh(merchantDashboardProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                accentColor: AppColors.neonWith(0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hola, ${user?.name ?? "Dueño"}',
                        style: context.textSm.textMuted),
                    4.h,
                    Text('Ventas del día', style: context.textXl.fontBold),
                    16.h,
                    Text(Formatters.usd(data.todaySalesUsd),
                        style: context.text3xl.fontBlack.textNeon),
                    4.h,
                    Text(Formatters.ves(data.todaySalesVes),
                        style: context.textLg.fontSemibold),
                  ],
                ),
              ),
              16.h,
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Tasa BCV',
                      value: Formatters.number(data.bcvRate),
                      icon: HeroIcons.currencyDollar,
                    ),
                  ),
                  12.w,
                  Expanded(
                    child: _StatCard(
                      label: 'Tickets hoy',
                      value: '${data.ticketCount}',
                      icon: HeroIcons.receiptPercent,
                    ),
                  ),
                ],
              ),
              12.h,
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Stock bajo',
                      value: '${data.lowStockCount}',
                      icon: HeroIcons.exclamationTriangle,
                      color: data.lowStockCount > 0
                          ? AppColors.warning
                          : AppColors.neon,
                    ),
                  ),
                  12.w,
                  Expanded(
                    child: _StatCard(
                      label: 'Modo',
                      value: 'Scan & Go',
                      icon: HeroIcons.bolt,
                    ),
                  ),
                ],
              ),
              20.h,
              Text('Accesos rápidos', style: context.textLg.fontBold),
              12.h,
              GlassCard(
                child: Column(
                  children: const [
                    _QuickHint(
                      icon: HeroIcons.archiveBox,
                      title: 'Inventario',
                      subtitle: 'Crea, edita y controla stock de productos.',
                    ),
                    Divider(height: 24),
                    _QuickHint(
                      icon: HeroIcons.banknotes,
                      title: 'Ventas',
                      subtitle: 'Historial de pagos en USD/VES y método usado.',
                    ),
                    Divider(height: 24),
                    _QuickHint(
                      icon: HeroIcons.clipboardDocumentCheck,
                      title: 'Cierre BDV',
                      subtitle: 'Concilia caja y genera cierres verificables.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.color = AppColors.neon,
  });

  final String label;
  final String value;
  final HeroIcons icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeroIcon(icon, color: color, size: 20),
          12.h,
          Text(value, style: context.textXl.fontBold),
          2.h,
          Text(label, style: context.textXs.textMuted),
        ],
      ),
    );
  }
}

class _QuickHint extends StatelessWidget {
  const _QuickHint({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final HeroIcons icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.neonSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: HeroIcon(icon, color: AppColors.neon, size: 20)),
        ),
        12.w,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textBase.fontSemibold),
              Text(subtitle, style: context.textXs.textMuted),
            ],
          ),
        ),
      ],
    );
  }
}
