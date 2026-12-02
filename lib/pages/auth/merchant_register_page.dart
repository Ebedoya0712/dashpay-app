import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons/heroicons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/tailwind_extensions.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/connectivity_error_dialog.dart';
import '../../features/auth/providers/auth_controller.dart';
import '../../routing/app_router.dart';

/// Referencia visual: assets/designs/Registro-1-comercio.png, Registro-2-comercio.png
class MerchantRegisterPage extends ConsumerStatefulWidget {
  const MerchantRegisterPage({super.key});

  @override
  ConsumerState<MerchantRegisterPage> createState() => _MerchantRegisterPageState();
}

class _MerchantRegisterPageState extends ConsumerState<MerchantRegisterPage> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  final _businessController = TextEditingController();
  final _rifController = TextEditingController();
  String? _commerceType;
  final _addressController = TextEditingController();
  final _repNameController = TextEditingController();
  final _businessPhoneController = TextEditingController();
  final _corpEmailController = TextEditingController();
  final _bankController = TextEditingController();
  final _bankIdController = TextEditingController();
  final _bankPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscure = true;
  bool _acceptedTerms = false;
  int _step = 0;

  @override
  void dispose() {
    _businessController.dispose();
    _rifController.dispose();
    _addressController.dispose();
    _repNameController.dispose();
    _businessPhoneController.dispose();
    _corpEmailController.dispose();
    _bankController.dispose();
    _bankIdController.dispose();
    _bankPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;
    setState(() => _step = 1);
  }

  Future<void> _submit() async {
    if (!(_step2FormKey.currentState?.validate() ?? false)) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes aceptar los Términos y Políticas de Privacidad'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    await ref.read(authControllerProvider.notifier).signUpMerchant(
          businessName: _businessController.text.trim(),
          rif: _rifController.text.trim().toUpperCase(),
          commerceType: _commerceType ?? '',
          address: _addressController.text.trim(),
          representativeName: _repNameController.text.trim(),
          businessPhone: _businessPhoneController.text.trim(),
          corporateEmail: _corpEmailController.text.trim(),
          bankName: _bankController.text.trim(),
          payoutId: _bankIdController.text.trim(),
          payoutPhone: _bankPhoneController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final isLoading = auth.isLoading;
    ref.listen(authControllerProvider, (_, next) {
      final error = next.error;
      if (error != null && mounted) {
        if (ConnectivityErrorDialog.isConnectivityFailure(error)) {
          ConnectivityErrorDialog.show(context, error);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString()),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          _bg(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: _step == 0 ? _buildStep1(isLoading) : _buildStep2(isLoading),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bg() {
    return Stack(children: [
      Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xFF0B552B), Color(0xFF083D1F), Color(0xFF052814), Color(0xFF021109), Color(0xFF000000)], stops: [0.0, 0.22, 0.45, 0.72, 1.0]))),
      Positioned(bottom: -80, left: -40, right: -40, child: IgnorePointer(child: Container(height: 260, decoration: BoxDecoration(gradient: RadialGradient(center: Alignment.bottomCenter, radius: 1.0, colors: [const Color(0xFF1DB954).withValues(alpha: 0.10), const Color(0xFF1DB954).withValues(alpha: 0.0)]))))),
    ]);
  }

  Widget _buildStep1(bool isLoading) {
    return Form(
      key: _step1FormKey,
      child: Column(key: const ValueKey('mstep1'), crossAxisAlignment: CrossAxisAlignment.center, children: [
        20.h,
        Image.asset('assets/images/logo/logo-transparente.png', height: 110, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
        28.h,
        Text('Registra tu comercio', textAlign: TextAlign.center, style: context.text3xl.fontBlack.copyWith(color: Colors.white, height: 1.1)),
        8.h,
        Text('Crea tu cuenta comercial', textAlign: TextAlign.center, style: context.textBase.copyWith(color: Colors.white.withValues(alpha: 0.70))),
        28.h,
        _glass(_field(_businessController, HeroIcons.buildingStorefront, validator: _req('Ingresa el nombre de la tienda / supermercado')), label: 'Nombre de la tienda / supermercado'),
        14.h,
        _glass(_field(_rifController, HeroIcons.identification, validator: Validators.rif), label: 'Documento fiscal / RIF'),
        14.h,
        _glass(DropdownButtonFormField<String>(
          initialValue: _commerceType,
          validator: (v) => v == null || v.isEmpty ? 'Selecciona el tipo de comercio' : null,
          dropdownColor: const Color(0xFF0E2416),
          icon: const HeroIcon(HeroIcons.chevronDown, color: Colors.white, size: 20),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: _dec(HeroIcons.tag),
          hint: Text('Selecciona una opción', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 14)),
          items: const [
            DropdownMenuItem(value: 'supermercado', child: Text('Supermercado')),
            DropdownMenuItem(value: 'tienda', child: Text('Tienda')),
            DropdownMenuItem(value: 'farmacia', child: Text('Farmacia')),
            DropdownMenuItem(value: 'restaurante', child: Text('Restaurante')),
            DropdownMenuItem(value: 'otro', child: Text('Otro')),
          ],
          onChanged: (v) => setState(() => _commerceType = v),
        ), label: 'Tipo de comercio'),
        14.h,
        _glass(_field(_addressController, HeroIcons.mapPin, validator: _req('Ingresa la dirección física de la tienda')), label: 'Dirección física de la tienda'),
        24.h,
        _BlueButton(label: 'Siguiente', loading: false, onPressed: isLoading ? null : _goNext),
        24.h,
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('¿Ya tienes una cuenta? ', style: context.textSm.copyWith(color: Colors.white.withValues(alpha: 0.72))),
          GestureDetector(onTap: () => context.go(AppRoutes.login), child: Text('Inicia Sesión', style: context.textSm.copyWith(color: const Color(0xFF2F80FF), fontWeight: FontWeight.w700))),
        ]),
        16.h,
      ]),
    );
  }

  Widget _buildStep2(bool isLoading) {
    return Form(
      key: _step2FormKey,
      child: Column(key: const ValueKey('mstep2'), crossAxisAlignment: CrossAxisAlignment.center, children: [
        Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: isLoading ? null : () => setState(() => _step = 0), icon: const HeroIcon(HeroIcons.arrowLeft, color: Colors.white))),
        8.h,
        Image.asset('assets/images/logo/logo-transparente.png', height: 110, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
        28.h,
        Text('Datos de contacto y cobro', textAlign: TextAlign.center, style: context.text3xl.fontBlack.copyWith(color: Colors.white, height: 1.1)),
        8.h,
        Text('Completa tu registro', textAlign: TextAlign.center, style: context.textBase.copyWith(color: Colors.white.withValues(alpha: 0.70))),
        28.h,
        _glass(_field(_repNameController, HeroIcons.user, validator: _req('Ingresa el nombre del representante')), label: 'Nombre del representante'),
        14.h,
        _glass(_field(_businessPhoneController, HeroIcons.phone, keyboardType: TextInputType.phone, validator: (v) => Validators.phone(v, message: 'Teléfono comercial inválido')), label: 'Teléfono comercial / Whatsapp'),
        14.h,
        _glass(_field(_corpEmailController, HeroIcons.envelope, keyboardType: TextInputType.emailAddress, validator: Validators.email), label: 'Correo electrónico corporativo'),
        18.h,
        Align(alignment: Alignment.centerLeft, child: Text('Datos bancarios para recibir pagos (Pago Móvil)', style: context.textSm.copyWith(color: Colors.white.withValues(alpha: 0.92), fontWeight: FontWeight.w700))),
        6.h,
        Align(alignment: Alignment.centerLeft, child: Text('Banco, Cédula/RIF y Teléfono donde los clientes transferirán.', style: context.textXs.copyWith(color: Colors.white.withValues(alpha: 0.62), height: 1.4))),
        12.h,
        _glass(_field(_bankController, HeroIcons.buildingLibrary, validator: _req('Ingresa el banco')), label: 'Banco'),
        14.h,
        _glass(_field(_bankIdController, HeroIcons.identification, validator: (v) => Validators.requiredField(v, 'Ingresa la cédula/RIF')), label: 'Cédula/RIF'),
        14.h,
        _glass(_field(_bankPhoneController, HeroIcons.devicePhoneMobile, keyboardType: TextInputType.phone, validator: Validators.phone), label: 'Teléfono'),
        14.h,
        _glass(TextFormField(
          controller: _passwordController, obscureText: _obscure, validator: Validators.password, onFieldSubmitted: (_) => _submit(),
          style: const TextStyle(color: Colors.white, fontSize: 15), cursorColor: Colors.white,
          decoration: _dec(HeroIcons.lockClosed, suffix: IconButton(onPressed: () => setState(() => _obscure = !_obscure), visualDensity: VisualDensity.compact, padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: HeroIcon(_obscure ? HeroIcons.eye : HeroIcons.eyeSlash, color: Colors.white, size: 20))),
        ), label: 'Contraseña'),
        16.h,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 24, height: 24, child: Checkbox(value: _acceptedTerms, onChanged: isLoading ? null : (v) => setState(() => _acceptedTerms = v ?? false), side: BorderSide(color: Colors.white.withValues(alpha: 0.6)), activeColor: const Color(0xFF1677FF), checkColor: Colors.white, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
          10.w,
          Expanded(child: Text('Al registrarte, aceptas nuestros Términos y Políticas de Privacidad', style: context.textSm.copyWith(color: Colors.white.withValues(alpha: 0.78), height: 1.35))),
        ]),
        24.h,
        _BlueButton(label: 'Registrarse', loading: isLoading, onPressed: isLoading ? null : _submit),
        14.h,
        _WhiteGoogleButton(onPressed: isLoading ? null : () {}),
        24.h,
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('¿Ya tienes una cuenta? ', style: context.textSm.copyWith(color: Colors.white.withValues(alpha: 0.72))),
          GestureDetector(onTap: () => context.go(AppRoutes.login), child: Text('Inicia Sesión', style: context.textSm.copyWith(color: const Color(0xFF2F80FF), fontWeight: FontWeight.w700))),
        ]),
        16.h,
      ]),
    );
  }

  String? Function(String?) _req(String msg) => (v) => (v == null || v.trim().isEmpty) ? msg : null;

  Widget _field(TextEditingController c, HeroIcons icon, {TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(controller: c, keyboardType: keyboardType, validator: validator, style: const TextStyle(color: Colors.white, fontSize: 15), cursorColor: Colors.white, decoration: _dec(icon));
  }

  InputDecoration _dec(HeroIcons icon, {Widget? suffix}) {
    return InputDecoration(
      suffixIcon: Padding(padding: const EdgeInsets.only(right: 16), child: Row(mainAxisSize: MainAxisSize.min, children: [if (suffix != null) ...[suffix, 8.w], HeroIcon(icon, color: Colors.white, size: 20)])),
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    );
  }

  Widget _glass(Widget child, {String? label}) {
    final field = ClipRRect(borderRadius: BorderRadius.circular(28), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28), child: Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0.06), Colors.white.withValues(alpha: 0.12)], stops: const [0.0, 0.55, 1.0]), border: Border.all(color: Colors.white.withValues(alpha: 0.24), width: 1.1), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 24, offset: const Offset(0, 10)), BoxShadow(color: Colors.white.withValues(alpha: 0.04), blurRadius: 2, offset: const Offset(-1, -1))]),
      child: Stack(children: [Positioned(top: 0, left: 18, right: 18, child: Container(height: 1.2, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.0), Colors.white.withValues(alpha: 0.50), Colors.white.withValues(alpha: 0.0)])))), child]),
    )));
    if (label == null) return field;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(left: 6, bottom: 8), child: Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 13, fontWeight: FontWeight.w600))), field]);
  }
}

class _BlueButton extends StatelessWidget {
  const _BlueButton({required this.label, required this.onPressed, required this.loading});
  final String label; final VoidCallback? onPressed; final bool loading;
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(opacity: enabled ? 1 : 0.7, child: SizedBox(width: double.infinity, height: 54, child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), color: const Color(0xFF1677FF), boxShadow: [BoxShadow(color: const Color(0xFF1677FF).withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8))]), child: Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(28), onTap: enabled ? onPressed : null, child: Center(child: loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.3, color: Colors.white)) : Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700))))))));
  }
}

class _WhiteGoogleButton extends StatelessWidget {
  const _WhiteGoogleButton({required this.onPressed});
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, height: 54, child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1F1F1F), elevation: 0, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Image.asset('assets/images/logo/google-g.png', width: 22, height: 22, errorBuilder: (_, _, _) => const FaIcon(FontAwesomeIcons.google, size: 20, color: Color(0xFFDB4437))), 12.w, const Text('Continuar con Google', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1F1F1F)))])));
  }
}
