import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/components.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/validators.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../features/merchant_owner/data/merchant_repository.dart';
import '../../features/merchant_owner/models/merchant_guard.dart';
import '../../features/merchant_owner/models/merchant_settings.dart';

final merchantSettingsProvider =
    FutureProvider.autoDispose<MerchantSettings>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchSettings();
});
final merchantGuardsProvider =
    FutureProvider.autoDispose<List<MerchantGuard>>((ref) {
  return ref.watch(merchantRepositoryProvider).fetchGuards();
});

class MerchantSettingsPage extends ConsumerStatefulWidget {
  const MerchantSettingsPage({super.key});

  @override
  ConsumerState<MerchantSettingsPage> createState() => _MerchantSettingsPageState();
}

class _MerchantSettingsPageState extends ConsumerState<MerchantSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _business = TextEditingController();
  final _rif = TextEditingController();
  final _bdv = TextEditingController();
  final _phone = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _business.dispose();
    _rif.dispose();
    _bdv.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _hydrate(MerchantSettings settings) {
    if (_loaded) return;
    _business.text = settings.businessName;
    _rif.text = settings.rif;
    _bdv.text = settings.bdvAccount;
    _phone.text = settings.bdvPhone;
    _loaded = true;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref.read(merchantRepositoryProvider).saveSettings(
            MerchantSettings(
              businessName: _business.text.trim(),
              rif: _rif.text.trim().toUpperCase(),
              bdvAccount: _bdv.text.replaceAll(RegExp(r'\s'), ''),
              bdvPhone: _phone.text.trim(),
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración guardada')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addGuard() async {
    final name = TextEditingController();
    final pin = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo guardia'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Nombre')),
            12.h,
            TextField(
              controller: pin,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'PIN (4 dígitos)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true) return;
    final pinError = Validators.pin(pin.text);
    if (name.text.trim().isEmpty || pinError != null) return;
    await ref.read(merchantRepositoryProvider).saveGuard(
          MerchantGuard(
            id: 'g_${DateTime.now().millisecondsSinceEpoch}',
            name: name.text.trim(),
            pin: pin.text.trim(),
          ),
        );
    ref.invalidate(merchantGuardsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(merchantSettingsProvider);
    final guards = ref.watch(merchantGuardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del negocio'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const HeroIcon(HeroIcons.arrowRightStartOnRectangle),
          ),
        ],
      ),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neon)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          _hydrate(data);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Datos del negocio', style: context.textLg.fontBold),
                      16.h,
                      TextFormField(controller: _business, decoration: const InputDecoration(labelText: 'Nombre del negocio')),
                      12.h,
                      TextFormField(
                        controller: _rif,
                        validator: Validators.rif,
                        decoration: const InputDecoration(labelText: 'RIF (J-12345678-9)'),
                      ),
                      12.h,
                      TextFormField(
                        controller: _bdv,
                        validator: Validators.bdvAccount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Cuenta BDV (20 dígitos)'),
                      ),
                      12.h,
                      TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(labelText: 'Teléfono Pago Móvil BDV'),
                      ),
                      16.h,
                      GlassButton(label: 'Guardar configuración', isLoading: _saving, onPressed: _saving ? null : _save),
                    ],
                  ),
                ),
              ),
              20.h,
              Row(
                children: [
                  Expanded(child: Text('Guardias', style: context.textLg.fontBold)),
                  IconButton(onPressed: _addGuard, icon: const HeroIcon(HeroIcons.userPlus, color: AppColors.neon)),
                ],
              ),
              8.h,
              guards.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator(color: AppColors.neon)),
                ),
                error: (e, _) => Text(e.toString()),
                data: (items) => Column(
                  children: items
                      .map((g) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              child: Row(
                                children: [
                                  const HeroIcon(HeroIcons.shieldCheck, color: AppColors.neon),
                                  12.w,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(g.name, style: context.textBase.fontSemibold),
                                        Text('PIN: ••••', style: context.textXs.textMuted),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      await ref.read(merchantRepositoryProvider).deleteGuard(g.id);
                                      ref.invalidate(merchantGuardsProvider);
                                    },
                                    icon: const HeroIcon(HeroIcons.trash, color: AppColors.danger),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
