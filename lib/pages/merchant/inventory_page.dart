import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/merchant_owner/data/merchant_repository.dart';

final merchantProductsProvider =
    FutureProvider.autoDispose<List<Product>>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchProducts();
});

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(merchantProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => _openEditor(context, ref),
            icon: const HeroIcon(HeroIcons.plusCircle),
            tooltip: 'Agregar producto',
          ),
        ],
      ),
      body: products.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.neon)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final p = items[index];
            final color = p.isOutOfStock
                ? AppColors.danger
                : p.isLowStock
                    ? AppColors.warning
                    : AppColors.neon;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: context.textBase.fontSemibold),
                          2.h,
                          Text('${p.category} · ${p.barcode}',
                              style: context.textXs.textMuted),
                          8.h,
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              NeonBadge(label: Formatters.usd(p.priceUsd), filled: true),
                              NeonBadge(
                                label: 'Stock ${p.stock}',
                                color: color,
                                filled: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(context, ref, product: p),
                      icon: const HeroIcon(HeroIcons.pencilSquare),
                    ),
                    IconButton(
                      onPressed: () async {
                        await ref
                            .read(merchantRepositoryProvider)
                            .deleteProduct(p.id);
                        ref.invalidate(merchantProductsProvider);
                      },
                      icon: const HeroIcon(HeroIcons.trash,
                          color: AppColors.danger),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, WidgetRef ref,
      {Product? product}) async {
    final name = TextEditingController(text: product?.name ?? '');
    final sku = TextEditingController(text: product?.sku ?? '');
    final barcode = TextEditingController(text: product?.barcode ?? '');
    final category = TextEditingController(text: product?.category ?? '');
    final price =
        TextEditingController(text: product?.priceUsd.toStringAsFixed(2) ?? '');
    final stock = TextEditingController(text: product?.stock.toString() ?? '0');

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(product == null ? 'Nuevo producto' : 'Editar producto',
                  style: Theme.of(context).textTheme.titleLarge),
              16.h,
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Nombre')),
              12.h,
              TextField(controller: sku, decoration: const InputDecoration(labelText: 'SKU')),
              12.h,
              TextField(controller: barcode, decoration: const InputDecoration(labelText: 'Código de barras')),
              12.h,
              TextField(controller: category, decoration: const InputDecoration(labelText: 'Categoría')),
              12.h,
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Precio USD'),
              ),
              12.h,
              TextField(
                controller: stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock'),
              ),
              16.h,
              GlassButton(
                label: 'Guardar',
                onPressed: () async {
                  final next = Product(
                    id: product?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                    sku: sku.text.trim(),
                    barcode: barcode.text.trim(),
                    name: name.text.trim(),
                    category: category.text.trim(),
                    priceUsd: double.tryParse(price.text.replaceAll(',', '.')) ?? 0,
                    stock: int.tryParse(stock.text) ?? 0,
                  );
                  await ref.read(merchantRepositoryProvider).saveProduct(next);
                  if (context.mounted) Navigator.pop(context, true);
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) ref.invalidate(merchantProductsProvider);
  }
}
