import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/errors/failure.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/customer_scan_go/data/customer_repository.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';

class BarcodeScannerPage extends ConsumerStatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  ConsumerState<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends ConsumerState<BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );

  String? _lastCode;
  bool _resolving = false;
  Product? _found;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final raw = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (raw == null || raw.isEmpty || raw == _lastCode || _resolving) return;
    setState(() {
      _lastCode = raw;
      _resolving = true;
      _error = null;
    });
    try {
      final product =
          await ref.read(customerRepositoryProvider).fetchByBarcode(raw);
      if (!mounted) return;
      setState(() => _found = product);
    } catch (error) {
      if (!mounted) return;
      final message = error is Failure ? error.message : error.toString();
      setState(() => _error = message);
    } finally {
      if (mounted) setState(() => _resolving = false);
    }
  }

  void _addFound() {
    final product = _found;
    if (product == null) return;
    ref.read(cartControllerProvider.notifier).addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} agregado al carrito')),
    );
    setState(() {
      _found = null;
      _error = null;
      _lastCode = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan & Go'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: const HeroIcon(HeroIcons.bolt),
            tooltip: 'Linterna',
          ),
          IconButton(
            onPressed: () => _controller.switchCamera(),
            icon: const HeroIcon(HeroIcons.camera),
            tooltip: 'Cambiar cámara',
          ),
          8.w,
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                    ),
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.neonWith(0.35),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: NeonBadge(
                          label: 'BCV ${Formatters.rate(cart.bcvRate)}',
                          filled: true,
                        ),
                      ),
                    ),
                    if (_resolving)
                      const Align(
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(color: AppColors.neon),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _found != null
                ? _ProductFoundCard(
                    product: _found!,
                    onAdd: _addFound,
                    onDismiss: () => setState(() {
                      _found = null;
                      _lastCode = null;
                    }),
                  )
                : _error != null
                    ? GlassCard(
                        accentColor: AppColors.dangerWith(0.4),
                        child: Row(
                          children: [
                            const HeroIcon(HeroIcons.exclamationTriangle,
                                color: AppColors.danger),
                            12.w,
                            Expanded(
                              child: Text(
                                _error!,
                                style: context.textSm.textDanger,
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() {
                                _error = null;
                                _lastCode = null;
                              }),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      )
                    : GlassCard(
                        child: Row(
                          children: [
                            const HeroIcon(HeroIcons.qrCode, color: AppColors.neon),
                            12.w,
                            Expanded(
                              child: Text(
                                'Apunta al código de barras del producto. El carrito se actualiza en vivo en USD y VES.',
                                style: context.textSm,
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ProductFoundCard extends StatelessWidget {
  const _ProductFoundCard({
    required this.product,
    required this.onAdd,
    required this.onDismiss,
  });

  final Product product;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      accentColor: AppColors.neonWith(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: context.textLg.fontBold),
                    2.h,
                    Text(
                      '${product.category} · SKU ${product.sku}',
                      style: context.textXs.textMuted,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDismiss,
                icon: const HeroIcon(HeroIcons.xMark),
              ),
            ],
          ),
          8.h,
          Row(
            children: [
              NeonBadge(label: Formatters.usd(product.priceUsd), filled: true),
              8.w,
              Text('Stock: ${product.stock}', style: context.textXs),
            ],
          ),
          16.h,
          GlassButton(
            label: 'Agregar al carrito',
            icon: const HeroIcon(HeroIcons.shoppingCart,
                size: 18, color: AppColors.background),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
