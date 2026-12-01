import 'package:flutter_test/flutter_test.dart';
import 'package:dashpay_app/core/network/api_client.dart';
import 'package:dashpay_app/features/auth/data/auth_repository.dart';
import 'package:dashpay_app/features/auth/models/user_role.dart';
import 'package:dashpay_app/routing/app_router.dart';

void main() {
  group('AuthRepository and Role Routing', () {
    late ApiClient apiClient;
    late AuthRepository authRepository;

    setUp(() {
      apiClient = ApiClient();
      authRepository = AuthRepository(apiClient: apiClient);
    });

    test('Customer demo login sets customer role and returns customer user', () async {
      final user = await authRepository.signInWithEmail(
        email: 'cliente@test.com',
        password: 'password123',
      );

      expect(user.role, UserRole.customer);
      expect(user.merchantId, isNull);
      expect(homeRouteFor(user.role), AppRoutes.customer);
    });

    test('Owner demo login sets owner role and returns merchantId', () async {
      final user = await authRepository.signInWithEmail(
        email: 'dueno@comercio.com',
        password: 'password123',
      );

      expect(user.role, UserRole.owner);
      expect(user.merchantId, isNotNull);
      expect(homeRouteFor(user.role), AppRoutes.merchant);
    });

    test('Customer registration returns customer user and routes to customer home', () async {
      final user = await authRepository.signUpWithEmail(
        name: 'Maria Perez',
        email: 'maria@gmail.com',
        password: 'password123',
        document: 'V-12345678',
        phone: '04141234567',
      );

      expect(user.role, UserRole.customer);
      expect(user.name, 'Maria Perez');
      expect(homeRouteFor(user.role), AppRoutes.customer);
    });

    test('Merchant registration returns owner user and routes to merchant home', () async {
      final user = await authRepository.signUpMerchant(
        businessName: 'Inversiones ABC',
        rif: 'J-123456789',
        commerceType: 'Supermercado',
        address: 'Av. Principal',
        representativeName: 'Carlos Gomez',
        businessPhone: '04147654321',
        corporateEmail: 'contacto@inversionesabc.com',
        bankName: 'Banco de Venezuela',
        payoutId: 'V-12345678',
        payoutPhone: '04147654321',
        password: 'password123',
      );

      expect(user.role, UserRole.owner);
      expect(user.merchantId, isNotNull);
      expect(homeRouteFor(user.role), AppRoutes.merchant);
    });

    test('Sign out clears session and token', () async {
      await authRepository.signInWithEmail(
        email: 'cliente@test.com',
        password: 'password123',
      );
      expect(apiClient.token, isNotNull);

      await authRepository.signOut();
      expect(apiClient.token, isNull);
    });
  });
}
