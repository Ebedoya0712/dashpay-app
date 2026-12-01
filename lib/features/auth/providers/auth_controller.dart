import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../models/auth_user.dart';
import '../models/user_role.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  FutureOr<AuthUser?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    return repo.restoreSession();
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.signInWithEmail(email: email, password: password);
    });
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String? document,
    String? phone,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.signUpWithEmail(
        name: name,
        email: email,
        password: password,
        document: document,
        phone: phone,
      );
    });
  }

  Future<void> signUpMerchant({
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
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.signUpMerchant(
        businessName: businessName,
        rif: rif,
        commerceType: commerceType,
        address: address,
        representativeName: representativeName,
        businessPhone: businessPhone,
        corporateEmail: corporateEmail,
        bankName: bankName,
        payoutId: payoutId,
        payoutPhone: payoutPhone,
        password: password,
      );
    });
  }

  void continueAsCustomer() {
    final repo = ref.read(authRepositoryProvider);
    state = AsyncData(repo.enterCustomerMode());
  }

  Future<void> signOut() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.signOut();
    state = const AsyncData(null);
  }

  UserRole? get currentRole => state.asData?.value?.role;
}
