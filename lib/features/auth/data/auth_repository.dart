import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../core/config/app_config.dart';
import '../../../core/errors/failure.dart';
import '../../../core/network/api_client.dart';
import '../models/auth_user.dart';
import '../models/user_role.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(apiClient: ref.watch(apiClientProvider));
});

class AuthRepository {
  AuthRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;
  AuthUser? _demoUser;

  SupabaseClient? get _supabaseOrNull {
    if (!AppConfig.supabaseConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<AuthUser?> restoreSession() async {
    final client = _supabaseOrNull;
    if (client == null) {
      return AppConfig.demoMode ? _demoUser : null;
    }

    final session = client.auth.currentSession;
    final user = client.auth.currentUser;
    if (session == null || user == null) return null;
    _api.setToken(session.accessToken);
    return await _resolveUser(user);
  }

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) {
      if (!AppConfig.demoMode) {
        throw const AuthFailure('Supabase no está configurado');
      }
      final role = _demoRoleForEmail(email);
      _demoUser = AuthUser(
        id: 'demo_${role.name}',
        email: email.trim().toLowerCase(),
        name: _demoNameForRole(role),
        role: role,
        merchantId: role == UserRole.customer ? null : 'demo_merchant',
      );
      _api.setToken('demo-token-${role.name}');
      return _demoUser!;
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user ?? client.auth.currentUser;
      final session = response.session ?? client.auth.currentSession;
      if (user == null || session == null) {
        throw const AuthFailure('No se pudo iniciar sesión');
      }
      _api.setToken(session.accessToken);
      return await _resolveUser(user);
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthMessage(error.message), code: error.code);
    } on Failure {
      rethrow;
    } catch (error) {
      throw AuthFailure(error.toString());
    }
  }

  /// Registro con confirmación inmediata vía backend (evita límite de correos)
  /// y con fallback directo a Supabase Auth si el backend no está disponible.
  Future<User> _createConfirmedUser({
    required Map<String, dynamic> body,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) {
      throw const AuthFailure('Supabase no está configurado');
    }

    try {
      final response = await _api.postMap('/auth/signup', body: body);
      final accessToken = response['access_token']?.toString();
      final refreshToken = response['refresh_token']?.toString();
      if (accessToken == null || refreshToken == null) {
        throw const AuthFailure(
            'No se pudo iniciar la sesión después del registro');
      }

      await client.auth.setSession(refreshToken, accessToken: accessToken);
      _api.setToken(accessToken);

      final user = client.auth.currentUser;
      if (user == null) {
        throw const AuthFailure('No se pudo obtener el usuario creado');
      }
      return user;
    } catch (e) {
      if (e is Failure &&
          (e.message.contains('ya se encuentra registrado') ||
              e.message.contains('already registered') ||
              e.message.contains('already exists'))) {
        rethrow;
      }

      try {
        final email = body['email']?.toString() ?? '';
        final password = body['password']?.toString() ?? '';
        final metadata = Map<String, dynamic>.from(body)
          ..remove('password')
          ..remove('email');
        final res = await client.auth.signUp(
          email: email,
          password: password,
          data: metadata,
        );
        if (res.session != null) {
          _api.setToken(res.session!.accessToken);
        }
        final user = res.user ?? client.auth.currentUser;
        if (user == null) {
          throw const AuthFailure('No se pudo registrar el usuario');
        }
        return user;
      } on AuthException catch (authErr) {
        throw AuthFailure(_mapAuthMessage(authErr.message), code: authErr.code);
      } catch (_) {
        if (e is Failure) rethrow;
        throw AuthFailure(e.toString());
      }
    }
  }

  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? document,
    String? phone,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) {
      if (!AppConfig.demoMode) {
        throw const AuthFailure('Supabase no está configurado');
      }
      _demoUser = AuthUser(
        id: 'demo_customer_${DateTime.now().millisecondsSinceEpoch}',
        email: email.trim().toLowerCase(),
        name: name.trim().isEmpty ? 'Usuario Demo' : name.trim(),
        role: UserRole.customer,
      );
      _api.setToken('demo-token-customer');
      return _demoUser!;
    }

    try {
      final user = await _createConfirmedUser(
        body: {
          'email': email.trim(),
          'password': password,
          'full_name': name.trim(),
          'role': UserRole.customer.name,
          if (document != null && document.trim().isNotEmpty)
            'document': document.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        },
      );
      return await _resolveUser(user, fallbackRole: UserRole.customer);
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthMessage(error.message), code: error.code);
    } on Failure {
      rethrow;
    } catch (error) {
      throw AuthFailure(error.toString());
    }
  }

  Future<AuthUser> signUpMerchant({
    required String businessName,
    required String rif,
    required String commerceType,
    required String address,
    required String representativeName,
    required String businessPhone,
    required String corporateEmail,
    required String bankName,
    required String payoutId,
    required String payoutPhone,
    required String password,
  }) async {
    final client = _supabaseOrNull;
    if (client == null) {
      if (!AppConfig.demoMode) {
        throw const AuthFailure('Supabase no está configurado');
      }
      _demoUser = AuthUser(
        id: 'demo_owner_${DateTime.now().millisecondsSinceEpoch}',
        email: corporateEmail.trim().toLowerCase(),
        name: representativeName.trim().isEmpty
            ? businessName.trim()
            : representativeName.trim(),
        role: UserRole.owner,
        merchantId: 'demo_merchant',
      );
      _api.setToken('demo-token-owner');
      return _demoUser!;
    }

    try {
      final user = await _createConfirmedUser(
        body: {
          'email': corporateEmail.trim(),
          'password': password,
          'full_name': representativeName.trim(),
          'role': UserRole.owner.name,
          'business_name': businessName.trim(),
        },
      );

      await _api.postMap('/merchants', body: {
        'business_name': businessName.trim(),
        'rif': rif.trim().toUpperCase(),
        'address': address.trim(),
        'commerce_type': commerceType.trim(),
        'representative_name': representativeName.trim(),
        'business_phone': businessPhone.trim(),
        'corporate_email': corporateEmail.trim(),
        'bank_name': bankName.trim(),
        'payout_id': payoutId.trim(),
        'payout_phone': payoutPhone.trim(),
      });

      return await _resolveUser(user, fallbackRole: UserRole.owner);
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthMessage(error.message), code: error.code);
    } on Failure {
      rethrow;
    } catch (error) {
      throw AuthFailure(error.toString());
    }
  }

  Future<void> signOut() async {
    _api.setToken(null);
    _demoUser = null;
    final client = _supabaseOrNull;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthMessage(error.message), code: error.code);
    }
  }

  AuthUser enterCustomerMode() {
    _demoUser = const AuthUser(
      id: 'customer_guest',
      email: 'cliente@dashpay.local',
      name: 'Cliente Scan&Go',
      role: UserRole.customer,
    );
    return _demoUser!;
  }

  Future<AuthUser> _resolveUser(User user, {UserRole? fallbackRole}) async {
    try {
      final me = await _api.getMap('/auth/me');
      return AuthUser(
        id: me['id']?.toString() ?? user.id,
        email: user.email ?? '',
        name: (me['full_name'] ?? user.email ?? 'Usuario').toString(),
        role: UserRole.fromRaw(me['role']?.toString()) ?? UserRole.customer,
        merchantId: me['merchant_id']?.toString(),
      );
    } on Failure catch (e) {
      // No DashPay profile means this is a plain customer account.
      if (e is NotFoundFailure || e.code == 'profile_not_found') {
        return _fromSupabaseUser(user, fallbackRole: fallbackRole ?? UserRole.customer);
      }
      // For other backend errors, still allow login with Supabase metadata.
      return _fromSupabaseUser(user, fallbackRole: fallbackRole);
    } catch (_) {
      return _fromSupabaseUser(user, fallbackRole: fallbackRole);
    }
  }

  AuthUser _fromSupabaseUser(User user, {UserRole? fallbackRole}) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final appMeta = user.appMetadata;
    final rawRole = metadata['role'] ?? appMeta['role'] ?? fallbackRole?.name;
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      name: (metadata['full_name'] ?? metadata['name'] ?? user.email ?? 'Usuario')
          .toString(),
      role: UserRole.fromRaw(rawRole?.toString()) ?? fallbackRole ?? UserRole.customer,
      merchantId: metadata['merchant_id']?.toString(),
    );
  }

  static String _mapAuthMessage(String message) {
    final m = message.toLowerCase();
    if (m.contains('invalid login credentials')) {
      return 'Correo o contraseña incorrectos';
    }
    if (m.contains('already registered') ||
        m.contains('already exists') ||
        m.contains('user already registered')) {
      return 'Este usuario ya se encuentra registrado. Por favor inicia sesión.';
    }
    if (m.contains('password should be at least')) {
      return 'La contraseña no cumple el mínimo requerido';
    }
    if (m.contains('email not confirmed')) {
      return 'Debes confirmar tu correo antes de iniciar sesión';
    }
    return message;
  }

  static UserRole _demoRoleForEmail(String email) {
    final value = email.toLowerCase();
    if (value.contains('guard') || value.contains('segur')) {
      return UserRole.guard;
    }
    if (value.contains('owner') ||
        value.contains('dueno') ||
        value.contains('dueño') ||
        value.contains('admin')) {
      return UserRole.owner;
    }
    return UserRole.customer;
  }

  static String _demoNameForRole(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return 'Dueño Demo';
      case UserRole.guard:
        return 'Guardia Demo';
      case UserRole.customer:
        return 'Cliente Demo';
    }
  }
}
