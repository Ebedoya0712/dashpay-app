import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/merchant_owner/data/merchant_repository.dart';
import '../../features/merchant_owner/models/cash_closure.dart';

final merchantClosuresProvider =
    FutureProvider.autoDispose<List<CashClosure>>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchClosures();
});

class CashClosuresPage extends ConsumerWidget {
  const CashClosuresPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final closures = ref.watch(merchantClosuresProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cierre de caja BDV'),
        backgroundColor: Colors.transparent,
      ),
      body: closures.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neon)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              accentColor: AppColors.neonWith(0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Conciliación BDV', style: context.textLg.fontBold),
                  8.h,
                  Text(
                    'Genera un cierre con totales USD/VES y conteo de transacciones. En producción el backend cruza contra movimientos BDV.',
                    style: context.textSm,
                  ),
                  16.h,
                  GlassButton(
                    label: 'Cerrar caja ahora',
                    icon: const HeroIcon(HeroIcons.clipboardDocumentCheck,
                        size: 18, color: AppColors.background),
                    onPressed: () async {
                      await ref.read(merchantRepositoryProvider).closeCashbox();
                      ref.invalidate(merchantClosuresProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cierre generado')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            20.h,
            Text('Cierres anteriores', style: context.textLg.fontBold),
            12.h,
            ...items.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(Formatters.dateTime(c.closedAt),
                                  style: context.textBase.fontSemibold),
                            ),
                            NeonBadge(label: c.verifiedBy, filled: true),
                          ],
                        ),
                        8.h,
                        Text(Formatters.usd(c.totalUsd),
                            style: context.textLg.fontBold.textNeon),
                        Text(Formatters.ves(c.totalVes), style: context.textSm),
                        4.h,
                        Text('${c.transactionCount} transacciones',
                            style: context.textXs.textMuted),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
