import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/demo_store.dart';
import '../../core/utils/formatters.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';

const Color _kDashGreen = Color(0xFF22B94D);

/// Vista principal del cliente tras iniciar sesión.
/// Referencia visual: assets/designs/Pagina de inicio-usuario normal.png
class CustomerHomePage extends ConsumerStatefulWidget {
  const CustomerHomePage({super.key});

  @override
  ConsumerState<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends ConsumerState<CustomerHomePage> {
  static const List<String> _stores = [
    'Forum SuperMayorista',
    'Farmatodo',
    'Central Madeirense',
    'Gama',
    'Bodegón Central',
  ];

  final TextEditingController _searchController = TextEditingController();
  bool _hideBalance = false;
  bool _showAll = false;
  bool _isLoading = true;
  double _balanceUsd = 124.50;
  String _lastTopUp = '+\$20.00 (Hoy)';
  String _selectedStore = _stores.first;
  String _query = '';

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _topUpDemo() {
    setState(() {
      _balanceUsd += 20.0;
      _lastTopUp = '+\$20.00 (Ahora)';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recarga demo +\$20.00 aplicada')),
    );
  }

  void _showMovements() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF101318),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Movimientos recientes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0x2622B94D),
                child: Icon(Icons.add, color: _kDashGreen),
              ),
              title: const Text('Recarga DashCoins',
                  style: TextStyle(color: Colors.white)),
              subtitle: Text(_lastTopUp,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
              trailing: const Text('+\$20.00',
                  style: TextStyle(
                      color: _kDashGreen, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickStore() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF101318),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _stores
              .map(
                (store) => ListTile(
                  leading: Icon(
                    Icons.location_on,
                    color: store == _selectedStore
                        ? _kDashGreen
                        : Colors.white54,
                  ),
                  title:
                      Text(store, style: const TextStyle(color: Colors.white)),
                  onTap: () => Navigator.pop(ctx, store),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _selectedStore = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).asData?.value;
    final cart = ref.watch(cartControllerProvider);
    final demoProducts = ref.read(demoStoreProvider.notifier).products;

    final filtered = demoProducts.where((p) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();

    final visibleProducts =
        _showAll || _query.isNotEmpty ? filtered : filtered.take(4).toList();

    final displayName =
        (user?.name.trim().isNotEmpty ?? false) ? user!.name : 'Juan Perez';
    final vesEquivalent = Formatters.number(_balanceUsd * cart.bcvRate);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: _CustomerHomeSkeleton(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Brillos ambientales sutiles para que el liquid glass refracte profundidad.
          Positioned(
            top: 70,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _kDashGreen.withValues(alpha: 0.14),
                      _kDashGreen.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF38BDF8).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
                  children: [
                _HeaderRow(
                  userName: displayName,
                  onBellTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tasa BCV actualizada · Sin alertas pendientes'),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _BalanceGlassCard(
                  balanceUsd: _balanceUsd,
                  vesEquivalent: vesEquivalent,
                  lastTopUp: _lastTopUp,
                  hidden: _hideBalance,
                  onToggleVisibility: () =>
                      setState(() => _hideBalance = !_hideBalance),
                  onTopUp: _topUpDemo,
                  onMovements: _showMovements,
                ),
                const SizedBox(height: 18),
                _StoreSelectorPill(
                  storeName: _selectedStore,
                  onTap: _pickStore,
                ),
                const SizedBox(height: 14),
                _SearchPill(
                  controller: _searchController,
                  storeName: _selectedStore,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Productos disponibles:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _showAll = !_showAll),
                      child: Text(
                        _showAll ? 'Ver menos' : 'Ver todos',
                        style: const TextStyle(
                          color: _kDashGreen,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (visibleProducts.isEmpty)
                  _DarkGlassBox(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(24),
                    child: const Center(
                      child: Text(
                        'No se encontraron productos',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (_, index) {
                      final product = visibleProducts[index];
                      final qty = cart.items
                              .where((i) => i.product.id == product.id)
                              .firstOrNull
                              ?.quantity ??
                          0;
                      return _ProductCard(
                        product: product,
                        quantity: qty,
                        onDecrement: qty > 0
                            ? () => ref
                                .read(cartControllerProvider.notifier)
                                .decrement(product.id)
                            : null,
                        onIncrement: () => ref
                            .read(cartControllerProvider.notifier)
                            .addProduct(product),
                      );
                    },
                  ),
                const SizedBox(height: 26),
                _AffiliatedMerchantsSection(
                  onMerchantTap: (name) {
                    setState(() => _selectedStore = name);
                    context.push('/customer/merchant?name=${Uri.encodeComponent(name)}');
                  },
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

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.userName, required this.onBellTap});

  final String userName;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    final initials = userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B3544), Color(0xFF131820)],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1.2,
            ),
          ),
          child: Center(
            child: Text(
              initials.isEmpty ? 'JP' : initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, Bienvenido:',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.56),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onBellTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 27,
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceGlassCard extends StatelessWidget {
  const _BalanceGlassCard({
    required this.balanceUsd,
    required this.vesEquivalent,
    required this.lastTopUp,
    required this.hidden,
    required this.onToggleVisibility,
    required this.onTopUp,
    required this.onMovements,
  });

  final double balanceUsd;
  final String vesEquivalent;
  final String lastTopUp;
  final bool hidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback onTopUp;
  final VoidCallback onMovements;

  @override
  Widget build(BuildContext context) {
    return _DarkGlassBox(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Saldo DashCoins:',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onToggleVisibility,
                child: Icon(
                  hidden ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hidden ? '\$ ••••••' : '\$ ${balanceUsd.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hidden ? '≈ •••••• Bs.' : '≈ $vesEquivalent Bs.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Última recarga: $lastTopUp',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.56),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              InkWell(
                onTap: onTopUp,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _kDashGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Recargar +',
                    style: TextStyle(
                      color: Color(0xFF0A140D),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: onMovements,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: const Text(
                    'Movimientos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoreSelectorPill extends StatelessWidget {
  const _StoreSelectorPill({required this.storeName, required this.onTap});

  final String storeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _DarkGlassBox(
        borderRadius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: _kDashGreen, size: 22),
            const SizedBox(width: 12),
            Text(
              'Estás en: ',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.56),
                fontSize: 14,
              ),
            ),
            Expanded(
              child: Text(
                storeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down,
                color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.controller,
    required this.storeName,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String storeName;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return _DarkGlassBox(
      borderRadius: 999,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
      child: Row(
        children: [
          const Icon(Icons.search, color: _kDashGreen, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              cursorColor: _kDashGreen,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                hintText: 'Buscar en:  $storeName',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.56),
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.quantity,
    required this.onIncrement,
    this.onDecrement,
  });

  final Product product;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    return _DarkGlassBox(
      borderRadius: 26,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.58),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: '\$ ',
                  style: TextStyle(
                    color: _kDashGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: product.priceUsd.toStringAsFixed(2),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _ProductVisual(product: product),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundStepButton(
                icon: Icons.remove,
                onTap: onDecrement,
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _kDashGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _RoundStepButton(
                icon: Icons.add,
                onTap: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundStepButton extends StatelessWidget {
  const _RoundStepButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),
          child: Icon(icon, size: 15, color: Colors.white),
        ),
      ),
    );
  }
}

class _ProductVisual extends StatelessWidget {
  const _ProductVisual({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Icon(
        Icons.shopping_bag_outlined,
        color: _kDashGreen.withValues(alpha: 0.9),
        size: 32,
      ),
    );

    final path = product.imageUrl;
    if (path == null || path.isEmpty) return fallback;
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _DarkGlassBox extends StatelessWidget {
  const _DarkGlassBox({
    required this.child,
    required this.borderRadius,
    required this.padding,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.13),
                  Colors.white.withValues(alpha: 0.035),
                  Colors.white.withValues(alpha: 0.08),
                ],
                stops: const [0.0, 0.52, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.17),
                width: 1.05,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 20,
                  right: 20,
                  child: Container(
                    height: 1.1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.36),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AffiliatedMerchantsSection extends StatelessWidget {
  const _AffiliatedMerchantsSection({required this.onMerchantTap});

  final ValueChanged<String> onMerchantTap;

  static const List<({String name, String asset})> _merchants = [
    (
      name: 'Farmatodo',
      asset: 'assets/images/comercios/farmatodo-seeklogo 1.png',
    ),
    (
      name: 'Forum SuperMayorista',
      asset: 'assets/images/comercios/Forum_idQxF4BJ4f_0 1.png',
    ),
    (
      name: 'Central Madeirense',
      asset:
          'assets/images/comercios/supermercados-central-madeirense-seeklogo 1.png',
    ),
    (
      name: 'Gama',
      asset: 'assets/images/comercios/Somos_Gama_idegRPrUvj_0 3.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Comercios afiliados:',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mostrando comercios afiliados'),
                  ),
                );
              },
              child: const Text(
                'Ver todos',
                style: TextStyle(
                  color: _kDashGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            const count = 4;
            const gap = 12.0;
            final cardSize =
                ((constraints.maxWidth - (gap * (count - 1))) / count)
                    .clamp(64.0, 96.0);

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _merchants.map((m) {
                return _MerchantGlassCard(
                  name: m.name,
                  imageAsset: m.asset,
                  size: cardSize,
                  onTap: () => onMerchantTap(m.name),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _MerchantGlassCard extends StatelessWidget {
  const _MerchantGlassCard({
    required this.name,
    required this.imageAsset,
    required this.size,
    required this.onTap,
  });

  final String name;
  final String imageAsset;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.035),
                  Colors.white.withValues(alpha: 0.08),
                ],
                stops: const [0.0, 0.52, 1.0],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.04),
                  blurRadius: 2,
                  offset: const Offset(-1, -1),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 10,
                  right: 10,
                  child: Container(
                    height: 1.1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.40),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.storefront_outlined,
                        color: _kDashGreen,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerHomeSkeleton extends StatefulWidget {
  const _CustomerHomeSkeleton();

  @override
  State<_CustomerHomeSkeleton> createState() => _CustomerHomeSkeletonState();
}

class _CustomerHomeSkeletonState extends State<_CustomerHomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = _c.value;
        return Stack(
          children: [
            Positioned(
              top: 70,
              right: -60,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _kDashGreen.withValues(alpha: 0.14),
                        _kDashGreen.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
                    children: [
                      Row(
                        children: [
                          _SkelBox(width: 48, height: 48, radius: 24, value: v),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SkelBox(width: 80, height: 12, radius: 6, value: v),
                                const SizedBox(height: 8),
                                _SkelBox(width: 140, height: 16, radius: 8, value: v),
                              ],
                            ),
                          ),
                          _SkelBox(width: 40, height: 40, radius: 20, value: v),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _SkelBox(height: 180, radius: 28, value: v),
                      const SizedBox(height: 18),
                      _SkelBox(height: 52, radius: 18, value: v),
                      const SizedBox(height: 14),
                      _SkelBox(height: 54, radius: 18, value: v),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          _SkelBox(width: 180, height: 20, radius: 8, value: v),
                          const Spacer(),
                          _SkelBox(width: 70, height: 16, radius: 8, value: v),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 4,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, __) => _SkelBox(radius: 22, value: v),
                      ),
                      const SizedBox(height: 26),
                      _SkelBox(width: 180, height: 20, radius: 8, value: v),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _SkelBox(height: 92, radius: 20, value: v)),
                          const SizedBox(width: 12),
                          Expanded(child: _SkelBox(height: 92, radius: 20, value: v)),
                          const SizedBox(width: 12),
                          Expanded(child: _SkelBox(height: 92, radius: 20, value: v)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SkelBox extends StatelessWidget {
  const _SkelBox({
    this.width,
    this.height,
    required this.radius,
    required this.value,
  });

  final double? width;
  final double? height;
  final double radius;
  final double value;

  @override
  Widget build(BuildContext context) {
    final slide = -1.5 + (value * 3.0);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.white.withValues(alpha: 0.07)),
          FractionallySizedBox(
            widthFactor: 0.55,
            alignment: Alignment(slide.clamp(-2.0, 2.0), 0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: 0.10),
                    Colors.white.withValues(alpha: 0.18),
                    Colors.white.withValues(alpha: 0.10),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
