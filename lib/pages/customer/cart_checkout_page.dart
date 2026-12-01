import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../routing/app_router.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';

class CartCheckoutPage extends ConsumerStatefulWidget {
  const CartCheckoutPage({super.key});

  @override
  ConsumerState<CartCheckoutPage> createState() => _CartCheckoutPageState();
}

class _CartCheckoutPageState extends ConsumerState<CartCheckoutPage> {
  String _paymentMethod = 'Pago Móvil BDV';

  static const _methods = [
    ('Pago Móvil BDV', FontAwesomeIcons.buildingColumns),
    ('Transferencia BDV', FontAwesomeIcons.moneyBillTransfer),
    ('Divisas USD', FontAwesomeIcons.dollarSign),
  ];

  Future<void> _checkout() async {
    final ticket = await ref
        .read(cartControllerProvider.notifier)
        .checkout(_paymentMethod);
    if (!mounted || ticket == null) return;
    context.go(AppRoutes.customerTicket);
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito en vivo'),
        backgroundColor: Colors.transparent,
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartControllerProvider.notifier).clear(),
              child: const Text('Vaciar'),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HeroIcon(HeroIcons.shoppingCart,
                          size: 48, color: AppColors.textMuted),
                      16.h,
                      Text('Tu carrito está vacío', style: context.textLg.fontBold),
                      8.h,
                      Text(
                        'Escanea productos en pasillo o usa Récipe IA para cargar tu compra.',
                        style: context.textSm,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassCard(
                  accentColor: AppColors.neonWith(0.3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total USD', style: context.textXs.textMuted),
                            Text(Formatters.usd(cart.totalUsd),
                                style: context.text2xl.fontBold.textNeon),
                            4.h,
                            Text(Formatters.ves(cart.totalVes),
                                style: context.textBase.fontSemibold),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          NeonBadge(
                            label: 'BCV ${Formatters.number(cart.bcvRate)}',
                            filled: true,
                          ),
                          8.h,
                          Text('${cart.totalUnits} artículos',
                              style: context.textXs.textMuted),
                        ],
                      ),
                    ],
                  ),
                ),
                16.h,
                ...cart.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name,
                                      style: context.textBase.fontSemibold),
                                  2.h,
                                  Text(
                                    '${Formatters.usd(item.product.priceUsd)} · ${Formatters.ves(item.product.priceUsd * cart.bcvRate)}',
                                    style: context.textXs.textMuted,
                                  ),
                                ],
                              ),
                            ),
                            _QtyButton(
                              icon: HeroIcons.minus,
                              onTap: () => ref
                                  .read(cartControllerProvider.notifier)
                                  .decrement(item.product.id),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('${item.quantity}',
                                  style: context.textLg.fontBold),
                            ),
                            _QtyButton(
                              icon: HeroIcons.plus,
                              neon: true,
                              onTap: () => ref
                                  .read(cartControllerProvider.notifier)
                                  .increment(item.product.id),
                            ),
                          ],
                        ),
                      ),
                    )),
                8.h,
                Text('Método de pago', style: context.textLg.fontBold),
                12.h,
                ..._methods.map((m) {
                  final selected = _paymentMethod == m.$1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      onTap: () => setState(() => _paymentMethod = m.$1),
                      accentColor: selected ? AppColors.neonWith(0.5) : null,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          FaIcon(m.$2,
                              size: 16,
                              color: selected
                                  ? AppColors.neon
                                  : AppColors.textMuted),
                          12.w,
                          Expanded(
                            child: Text(m.$1,
                                style: selected
                                    ? context.textBase.fontSemibold
                                    : context.textBase),
                          ),
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: selected ? AppColors.neon : AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                12.h,
                GlassButton(
                  label: 'Generar Ticket QR Verde',
                  icon: const HeroIcon(HeroIcons.qrCode,
                      size: 18, color: AppColors.background),
                  isLoading: cart.isCheckingOut,
                  onPressed: cart.isCheckingOut ? null : _checkout,
                ),
                8.h,
                Text(
                  'Al pagar se genera un ticket QR firmado. El guardia lo valida en la salida para verificar cantidad de artículos.',
                  style: context.textXs.textMuted,
                  textAlign: TextAlign.center,
                ),
                24.h,
              ],
            ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap, this.neon = false});

  final HeroIcons icon;
  final VoidCallback onTap;
  final bool neon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: neon ? AppColors.neonSoft : AppColors.glassTint,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: neon ? AppColors.neonWith(0.4) : AppColors.glassBorder,
          ),
        ),
        child: Center(
          child: HeroIcon(icon,
              size: 16, color: neon ? AppColors.neon : AppColors.textSecondary),
        ),
      ),
    );
  }
}
