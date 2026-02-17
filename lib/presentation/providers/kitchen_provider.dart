import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../data/repositories/kitchen_repository.dart';
import '../../models/akivex/kitchen_order.dart';

/// Estado de comandas de cocina
class KitchenState {
  final List<KitchenOrder> orders;
  final bool isLoading;
  final String? error;

  const KitchenState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
  });

  KitchenState copyWith({
    List<KitchenOrder>? orders,
    bool? isLoading,
    String? error,
  }) {
    return KitchenState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Filtra órdenes por estación
  List<KitchenOrder> getOrdersByStation(KitchenStation station) {
    return orders.where((o) => o.station == station).toList();
  }

  /// Filtra órdenes por estado
  List<KitchenOrder> getOrdersByStatus(KitchenStatus status) {
    return orders.where((o) => o.status == status).toList();
  }
}

/// Notifier para gestión de comandas
class KitchenNotifier extends StateNotifier<KitchenState> {
  final KitchenRepository _repository;

  KitchenNotifier(this._repository) : super(const KitchenState());

  /// Carga comandas con filtros opcionales
  Future<void> loadKitchenOrders({
    KitchenStation? station,
    KitchenStatus? status,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final orders = await _repository.getKitchenOrders(
        station: station,
        status: status,
      );

      state = state.copyWith(
        orders: orders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Envía una orden a cocina
  Future<void> sendToKitchen({
    required int orderId,
    required KitchenStation station,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final kitchenOrder = await _repository.sendToKitchen(
        orderId: orderId,
        station: station,
        notes: notes,
      );

      state = state.copyWith(
        orders: [...state.orders, kitchenOrder],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Actualiza el estado de una comanda
  Future<void> updateOrderStatus({
    required int kitchenOrderId,
    required KitchenStatus status,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updated = await _repository.updateKitchenOrderStatus(
        kitchenOrderId: kitchenOrderId,
        status: status,
      );

      final orders = state.orders.map((o) {
        return o.id == kitchenOrderId ? updated : o;
      }).toList();

      state = state.copyWith(
        orders: orders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider del notifier
final kitchenProvider =
    StateNotifierProvider<KitchenNotifier, KitchenState>((ref) {
  final repository = ref.watch(kitchenRepositoryProvider);
  return KitchenNotifier(repository);
});
