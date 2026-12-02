import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/demo_store.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';
import 'customer_shell_page.dart';

const Color _kDashGreen = Color(0xFF22B94D);

/// Vista de detalle de un comercio afiliado con selector de sede, buscador y productos.
/// Referencia visual: assets/designs/Pagina al selecionar un comercio y ver sus sedes con sus productos.png
class MerchantDetailPage extends ConsumerStatefulWidget {
  const MerchantDetailPage({super.key, required this.merchantName});

  final String merchantName;

  @override
  ConsumerState<MerchantDetailPage> createState() => _MerchantDetailPageState();
}

class _MerchantDetailPageState extends ConsumerState<MerchantDetailPage> {
  static const List<String> _branches = [
    'Chacaito',
    'Las Mercedes',
    'Chacao',
    'La Castellana',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedBranch = _branches.first;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _asset {
    switch (widget.merchantName.toLowerCase()) {
      case 'farmatodo':
        return 'assets/images/comercios/farmatodo-seeklogo 1.png';
      case 'forum supermayorista':
        return 'assets/images/comercios/Forum_idQxF4BJ4f_0 1.png';
      case 'central madeirense':
        return 'assets/images/comercios/supermercados-central-madeirense-seeklogo 1.png';
      case 'gama':
        return 'assets/images/comercios/Somos_Gama_idegRPrUvj_0 3.png';
      default:
        return 'assets/images/logo/logo-transparente.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final allProducts = ref.read(demoStoreProvider.notifier).products;
    final q = _query.trim().toLowerCase();
    final products = q.isEmpty
        ? allProducts
        : allProducts
            .where((p) =>
                p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q))
            .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                  child: Row(
                    children: [
                      _CircleBackButton(
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Image.asset(
                        _asset,
                        width: 30,
                        height: 26,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 20),
                            children: [
                              TextSpan(
                                text: 'Comercio:  ',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.48),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              TextSpan(
                                text: widget.merchantName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _BranchSelectPill(
                    branches: _branches,
                    selectedBranch: _selectedBranch,
                    onChanged: (branch) =>
                        setState(() => _selectedBranch = branch),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _BranchSearchPill(
                    controller: _searchController,
                    branchName: _selectedBranch,
                    query: _query,
                    onChanged: (v) => setState(() => _query = v),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: products.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 108),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: _DarkGlassBox(
                              borderRadius: 22,
                              padding: const EdgeInsets.all(24),
                              child: const Center(
                                heightFactor: 1,
                                child: Text(
                                  'No se encontraron productos',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 108),
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (_, i) {
                            final product = products[i];
                            final qty = cart.items
                                    .where((it) => it.product.id == product.id)
                                    .firstOrNull
                                    ?.quantity ??
                                0;
                            return _MerchantProductCard(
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
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomerLiquidGlassBottomBar(
        selectedIndex: 0,
        cartCount: cart.totalUnits,
        onSelect: (i) {
          ref.read(customerTabProvider.notifier).select(i);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.18),
                    Colors.white.withValues(alpha: 0.045),
                    Colors.white.withValues(alpha: 0.10),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                  width: 1.1,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BranchSelectPill extends StatelessWidget {
  const _BranchSelectPill({
    required this.branches,
    required this.selectedBranch,
    required this.onChanged,
  });

  final List<String> branches;
  final String selectedBranch;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      color: const Color(0xFF14181F),
      elevation: 10,
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
      ),
      itemBuilder: (_) => branches
          .map(
            (branch) => PopupMenuItem<String>(
              value: branch,
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 18,
                    color: branch == selectedBranch
                        ? _kDashGreen
                        : Colors.white54,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    branch,
                    style: TextStyle(
                      color: branch == selectedBranch
                          ? Colors.white
                          : Colors.white70,
                      fontWeight: branch == selectedBranch
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: _DarkGlassBox(
        borderRadius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: _kDashGreen, size: 21),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 16.5),
                  children: [
                    TextSpan(
                      text: 'Sede:  ',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.48),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    TextSpan(
                      text: selectedBranch,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchSearchPill extends StatelessWidget {
  const _BranchSearchPill({
    required this.controller,
    required this.branchName,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String branchName;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return _DarkGlassBox(
      borderRadius: 999,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
      child: Row(
        children: [
          const Icon(Icons.search, color: _kDashGreen, size: 22),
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
                hintText: 'Buscar en:  $branchName',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.50),
                  fontSize: 15,
                ),
              ),
            ),
          ),
          if (query.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close_rounded,
                color: Colors.white.withValues(alpha: 0.65),
                size: 19,
              ),
            ),
        ],
      ),
    );
  }
}

class _MerchantProductCard extends StatelessWidget {
  const _MerchantProductCard({
    required this.product,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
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
              _RoundStepButton(icon: Icons.remove, onTap: onDecrement),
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
              _RoundStepButton(icon: Icons.add, onTap: onIncrement),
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
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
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
      return Image.network(path,
          fit: BoxFit.contain, errorBuilder: (_, _, _) => fallback);
    }
    return Image.asset(path,
        fit: BoxFit.contain, errorBuilder: (_, _, _) => fallback);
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
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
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
