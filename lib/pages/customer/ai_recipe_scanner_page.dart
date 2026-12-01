import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:heroicons/heroicons.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../features/customer_scan_go/data/customer_repository.dart';
import '../../features/customer_scan_go/models/product.dart';
import '../../features/customer_scan_go/providers/cart_controller.dart';

class AiRecipeScannerPage extends ConsumerStatefulWidget {
  const AiRecipeScannerPage({super.key});

  @override
  ConsumerState<AiRecipeScannerPage> createState() => _AiRecipeScannerPageState();
}

class _AiRecipeScannerPageState extends ConsumerState<AiRecipeScannerPage> {
  final _picker = ImagePicker();
  final _textController = TextEditingController();
  bool _loading = false;
  String? _imageName;
  List<Product> _suggestions = const [];
  final Set<String> _selected = {};

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;
    setState(() {
      _imageName = file.name;
      _loading = true;
    });
    try {
      final repo = ref.read(customerRepositoryProvider);
      final results = await repo.scanRecipe(
        text: _textController.text,
        imagePath: file.path,
      );
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _selected
          ..clear()
          ..addAll(results.map((p) => p.id));
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _scanTextOnly() async {
    if (_textController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final results = await ref
          .read(customerRepositoryProvider)
          .scanRecipe(text: _textController.text);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _selected
          ..clear()
          ..addAll(results.map((p) => p.id));
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addSelected() {
    final cart = ref.read(cartControllerProvider.notifier);
    final selected =
        _suggestions.where((p) => _selected.contains(p.id)).toList();
    for (final p in selected) {
      cart.addProduct(p);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${selected.length} productos agregados al carrito')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Récipe / Lista con IA'),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            accentColor: AppColors.neonWith(0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FaIcon(FontAwesomeIcons.wandMagicSparkles,
                        color: AppColors.neon, size: 18),
                    10.w,
                    Text('Comprar por foto / récipe',
                        style: context.textLg.fontBold),
                  ],
                ),
                8.h,
                Text(
                  'Toma una foto a un récipe médico o lista de compras. La IA sugiere productos y los cargas al carrito en un toque.',
                  style: context.textSm,
                ),
                16.h,
                TextField(
                  controller: _textController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Ej: harina, arroz, aceite para arepas...',
                    labelText: 'Lista o texto del récipe (opcional)',
                  ),
                ),
                16.h,
                Row(
                  children: [
                    Expanded(
                      child: GlassButton(
                        label: 'Cámara',
                        icon: const HeroIcon(HeroIcons.camera,
                            size: 18, color: AppColors.background),
                        onPressed:
                            _loading ? null : () => _pickImage(ImageSource.camera),
                      ),
                    ),
                    12.w,
                    Expanded(
                      child: GlassButton(
                        label: 'Galería',
                        variant: GlassButtonVariant.neonOutline,
                        icon: const HeroIcon(HeroIcons.photo,
                            size: 18, color: AppColors.neon),
                        onPressed: _loading
                            ? null
                            : () => _pickImage(ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
                12.h,
                GlassButton(
                  label: 'Analizar texto',
                  variant: GlassButtonVariant.outlined,
                  icon: const HeroIcon(HeroIcons.sparkles, size: 18),
                  onPressed: _loading ? null : _scanTextOnly,
                ),
                if (_imageName != null) ...[
                  12.h,
                  Text('Imagen: $_imageName', style: context.textXs.textMuted),
                ],
              ],
            ),
          ),
          20.h,
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.neon),
              ),
            )
          else if (_suggestions.isNotEmpty) ...[
            Row(
              children: [
                Text('Sugerencias IA', style: context.textLg.fontBold),
                const Spacer(),
                NeonBadge(
                  label: '${_selected.length} seleccionados',
                  filled: true,
                ),
              ],
            ),
            12.h,
            ..._suggestions.map((product) {
              final selected = _selected.contains(product.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  onTap: () => setState(() {
                    if (selected) {
                      _selected.remove(product.id);
                    } else {
                      _selected.add(product.id);
                    }
                  }),
                  accentColor: selected ? AppColors.neonWith(0.5) : null,
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected ? AppColors.neon : AppColors.textMuted,
                      ),
                      12.w,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: context.textBase.fontSemibold),
                            2.h,
                            Text(product.category, style: context.textXs.textMuted),
                          ],
                        ),
                      ),
                      Text(Formatters.usd(product.priceUsd),
                          style: context.textSm.fontBold.textNeon),
                    ],
                  ),
                ),
              );
            }),
            8.h,
            GlassButton(
              label: 'Agregar seleccionados al carrito',
              icon: const HeroIcon(HeroIcons.shoppingCart,
                  size: 18, color: AppColors.background),
              onPressed: _selected.isEmpty ? null : _addSelected,
            ),
          ] else
            GlassCard(
              child: Column(
                children: [
                  const HeroIcon(HeroIcons.clipboardDocumentList,
                      size: 42, color: AppColors.textMuted),
                  12.h,
                  Text(
                    'Aún no hay sugerencias. Sube una foto o escribe tu lista para que la IA arme el carrito.',
                    style: context.textSm,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
