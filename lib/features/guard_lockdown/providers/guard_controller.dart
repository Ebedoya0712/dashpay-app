import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/guard_repository.dart';
import '../models/verification_event.dart';

class GuardState {
  const GuardState({
    this.unlocked = false,
    this.isUnlocking = false,
    this.isVerifying = false,
    this.lastEvent,
    this.history = const [],
    this.error,
  });

  final bool unlocked;
  final bool isUnlocking;
  final bool isVerifying;
  final VerificationEvent? lastEvent;
  final List<VerificationEvent> history;
  final String? error;

  GuardState copyWith({
    bool? unlocked,
    bool? isUnlocking,
    bool? isVerifying,
    VerificationEvent? lastEvent,
    List<VerificationEvent>? history,
    String? error,
    bool clearError = false,
  }) {
    return GuardState(
      unlocked: unlocked ?? this.unlocked,
      isUnlocking: isUnlocking ?? this.isUnlocking,
      isVerifying: isVerifying ?? this.isVerifying,
      lastEvent: lastEvent ?? this.lastEvent,
      history: history ?? this.history,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final guardControllerProvider =
    NotifierProvider<GuardController, GuardState>(GuardController.new);

class GuardController extends Notifier<GuardState> {
  @override
  GuardState build() => const GuardState();

  Future<bool> unlock(String pin) async {
    state = state.copyWith(isUnlocking: true, clearError: true);
    try {
      await ref.read(guardRepositoryProvider).unlockWithPin(pin);
      final history = await ref.read(guardRepositoryProvider).history();
      state = state.copyWith(unlocked: true, isUnlocking: false, history: history);
      return true;
    } catch (error) {
      state = state.copyWith(isUnlocking: false, error: error.toString());
      return false;
    }
  }

  void lock() {
    state = state.copyWith(unlocked: false);
  }

  Future<void> verify(String raw, {String? guardName}) async {
    if (raw.trim().isEmpty || state.isVerifying) return;
    state = state.copyWith(isVerifying: true, clearError: true);
    try {
      final event = await ref
          .read(guardRepositoryProvider)
          .verify(raw, guardName: guardName);
      final history = await ref.read(guardRepositoryProvider).history();
      state = state.copyWith(
        isVerifying: false,
        lastEvent: event,
        history: history,
      );
    } catch (error) {
      state = state.copyWith(isVerifying: false, error: error.toString());
    }
  }

  Future<void> refreshHistory() async {
    try {
      final history = await ref.read(guardRepositoryProvider).history();
      state = state.copyWith(history: history);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }
}
