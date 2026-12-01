import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/customer_repository.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/ticket.dart';

class CartState {
  const CartState({
    this.items = const [],
    this.bcvRate = 42.50,
    this.isLoadingRate = false,
    this.isCheckingOut = false,
    this.lastTicket,
    this.error,
  });

  final List<CartItem> items;
  final double bcvRate;
  final bool isLoadingRate;
  final bool isCheckingOut;
  final Ticket? lastTicket;
  final String? error;

  double get totalUsd =>
      items.fold<double>(0, (sum, item) => sum + item.lineTotalUsd);
  double get totalVes => totalUsd * bcvRate;
  int get totalUnits => items.fold<int>(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    List<CartItem>? items,
    double? bcvRate,
    bool? isLoadingRate,
    bool? isCheckingOut,
    Ticket? lastTicket,
    bool clearTicket = false,
    String? error,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      bcvRate: bcvRate ?? this.bcvRate,
      isLoadingRate: isLoadingRate ?? this.isLoadingRate,
      isCheckingOut: isCheckingOut ?? this.isCheckingOut,
      lastTicket: clearTicket ? null : (lastTicket ?? this.lastTicket),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final cartControllerProvider =
    NotifierProvider<CartController, CartState>(CartController.new);

class CartController extends Notifier<CartState> {
  @override
  CartState build() {
    Future.microtask(refreshRate);
    return const CartState();
  }

  Future<void> refreshRate() async {
    state = state.copyWith(isLoadingRate: true, clearError: true);
    try {
      final rate = await ref.read(customerRepositoryProvider).getBcvRate();
      state = state.copyWith(bcvRate: rate, isLoadingRate: false);
    } catch (error) {
      state = state.copyWith(isLoadingRate: false, error: error.toString());
    }
  }

  void addProduct(Product product, {int quantity = 1}) {
    final items = [...state.items];
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      items.add(CartItem(product: product, quantity: quantity));
    } else {
      final current = items[index];
      items[index] = current.copyWith(quantity: current.quantity + quantity);
    }
    state = state.copyWith(items: items, clearError: true);
  }

  void increment(String productId) {
    final items = state.items.map((item) {
      if (item.product.id != productId) return item;
      return item.copyWith(quantity: item.quantity + 1);
    }).toList();
    state = state.copyWith(items: items);
  }

  void decrement(String productId) {
    final items = <CartItem>[];
    for (final item in state.items) {
      if (item.product.id != productId) {
        items.add(item);
      } else if (item.quantity > 1) {
        items.add(item.copyWith(quantity: item.quantity - 1));
      }
    }
    state = state.copyWith(items: items);
  }

  void remove(String productId) {
    state = state.copyWith(
      items: state.items.where((i) => i.product.id != productId).toList(),
    );
  }

  void clear() {
    state = state.copyWith(items: const [], clearTicket: true, clearError: true);
  }

  Future<Ticket?> checkout(String paymentMethod) async {
    if (state.items.isEmpty) return null;
    state = state.copyWith(isCheckingOut: true, clearError: true);
    try {
      final ticket = await ref.read(customerRepositoryProvider).checkout(
            items: state.items,
            paymentMethod: paymentMethod,
          );
      state = state.copyWith(
        isCheckingOut: false,
        lastTicket: ticket,
        items: const [],
      );
      return ticket;
    } catch (error) {
      state = state.copyWith(isCheckingOut: false, error: error.toString());
      return null;
    }
  }

  Future<void> refreshLastTicketQr() async {
    final ticket = state.lastTicket;
    if (ticket == null) return;
    try {
      final refreshed =
          await ref.read(customerRepositoryProvider).refreshQr(ticket);
      state = state.copyWith(lastTicket: refreshed);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }
}
