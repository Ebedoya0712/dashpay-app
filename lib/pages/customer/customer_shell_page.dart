import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_controller.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';
import 'barcode_scanner_page.dart';
import 'cart_checkout_page.dart';
import 'customer_home_page.dart';
import 'qr_ticket_page.dart';

const Color _kMenuGreen = Color(0xFF22B94D);

final customerTabProvider = NotifierProvider<CustomerTabNotifier, int>(
  CustomerTabNotifier.new,
);

class CustomerTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

/// Shell del cliente con barra inferior flotante tipo Liquid Glass.
/// Referencia visual: assets/designs/menu.png
class CustomerShellPage extends ConsumerWidget {
  const CustomerShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(customerTabProvider);
    final cartCount = ref.watch(
      cartControllerProvider.select((s) => s.totalUnits),
    );

    final body = switch (index) {
      0 => const CustomerHomePage(),
      1 => const CartCheckoutPage(),
      // Montamos el escáner solo cuando está activo para no pedir cámara en inicio.
      2 => const BarcodeScannerPage(),
      3 => const QrTicketPage(),
      _ => const _CustomerProfileView(),
    };

    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: body,
      bottomNavigationBar: CustomerLiquidGlassBottomBar(
        selectedIndex: index,
        cartCount: cartCount,
        onSelect: (i) => ref.read(customerTabProvider.notifier).select(i),
      ),
    );
  }
}

class CustomerLiquidGlassBottomBar extends StatelessWidget {
  const CustomerLiquidGlassBottomBar({
    super.key,
    required this.selectedIndex,
    required this.cartCount,
    required this.onSelect,
  });

  final int selectedIndex;
  final int cartCount;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: SizedBox(
              height: 64,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF161A20).withValues(alpha: 0.78),
                              const Color(0xFF0A0D11).withValues(alpha: 0.88),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.50),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _NavIcon(
                                icon: Icons.home_rounded,
                                selected: selectedIndex == 0,
                                onTap: () => onSelect(0),
                                tooltip: 'Inicio',
                              ),
                            ),
                            Expanded(
                              child: _CartNavIcon(
                                count: cartCount,
                                selected: selectedIndex == 1,
                                onTap: () => onSelect(1),
                              ),
                            ),
                            const SizedBox(width: 62),
                            Expanded(
                              child: _NavIcon(
                                icon: Icons.receipt_long_rounded,
                                selected: selectedIndex == 3,
                                onTap: () => onSelect(3),
                                tooltip: 'Tickets',
                              ),
                            ),
                            Expanded(
                              child: _NavIcon(
                                icon: Icons.person_rounded,
                                selected: selectedIndex == 4,
                                onTap: () => onSelect(4),
                                tooltip: 'Perfil',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    child: GestureDetector(
                      onTap: () => onSelect(2),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _kMenuGreen,
                          border: Border.all(
                            color: selectedIndex == 2
                                ? Colors.white.withValues(alpha: 0.65)
                                : Colors.white.withValues(alpha: 0.12),
                            width: selectedIndex == 2 ? 1.8 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _kMenuGreen.withValues(alpha: 0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.qr_code_scanner_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(
        icon,
        size: 23,
        color: selected ? _kMenuGreen : Colors.white,
      ),
    );
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'Carrito',
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.shopping_cart_rounded,
            size: 22,
            color: selected ? _kMenuGreen : Colors.white,
          ),
          if (count > 0)
            Positioned(
              top: -5,
              right: -7,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CustomerProfileView extends ConsumerWidget {
  const _CustomerProfileView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 36,
                    backgroundColor: Color(0x2622B94D),
                    child: Icon(Icons.person_rounded,
                        size: 38, color: _kMenuGreen),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? 'Cliente DashPay',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () =>
                          ref.read(authControllerProvider.notifier).signOut(),
                      child: const Text('Cerrar sesión'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
