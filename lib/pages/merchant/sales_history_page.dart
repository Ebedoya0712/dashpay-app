import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/merchant_owner/data/merchant_repository.dart';
import '../../features/merchant_owner/models/sale_record.dart';

final merchantSalesProvider = FutureProvider.autoDispose<List<SaleRecord>>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchSales();
});

class SalesHistoryPage extends ConsumerWidget {
  const SalesHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(merchantSalesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de ventas'), backgroundColor: Colors.transparent),
      body: sales.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neon)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final s = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(s.customer, style: context.textBase.fontSemibold)),
                        NeonBadge(label: s.method, filled: true),
                      ],
                    ),
                    8.h,
                    Text(Formatters.usd(s.totalUsd), style: context.textLg.fontBold.textNeon),
                    Text(Formatters.ves(s.totalVes), style: context.textSm),
                    4.h,
                    Text(Formatters.dateTime(s.createdAt), style: context.textXs.textMuted),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
