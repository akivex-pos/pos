import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../core/cache/cache_manager.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/network/websocket_client.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/akivex/order.dart';
import '../../models/akivex/order_split.dart';

/// Estado de órdenes
class OrderState {
  final List<Order> orders;
  final Order? currentOrder;
  final OrderSplit? currentSplit;
  final bool isLoading;
  final String? error;

  const OrderState({
    this.orders = const [],
    this.currentOrder,
    this.currentSplit,
    this.isLoading = false,
    this.error,
  });

  OrderState copyWith({
    List<Order>? orders,
    Order? currentOrder,
    OrderSplit? currentSplit,
    bool? isLoading,
    String? error,
    bool clearCurrentOrder = false,
    bool clearCurrentSplit = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      currentOrder: clearCurrentOrder ? null : (currentOrder ?? this.currentOrder),
      currentSplit: clearCurrentSplit ? null : (currentSplit ?? this.currentSplit),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier para gestión de órdenes
class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepository _repository;
  final CacheManager _cacheManager;
  final AnalyticsService _analytics;
  final WebSocketClient _webSocket;

  OrderNotifier(
    this._repository,
    this._cacheManager,
    this._analytics,
    this._webSocket,
  ) : super(const OrderState()) {
    _initWebSocket();
  }

  /// Inicializa WebSocket para actualizaciones en tiempo real
  void _initWebSocket() {
    _webSocket.connect();
    _webSocket.messages.listen((message) {
      if (message['type'] == 'order_updated') {
        loadOrders(); // Recargar órdenes cuando hay cambios
      }
    });
  }

  /// Carga todas las órdenes con estrategia de caché
  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Usar estrategia Network-First para órdenes (datos críticos)
      final orders = await _cacheManager.networkFirst<List<Order>>(
        key: 'orders_list',
        fetcher: () => _repository.getOrders(),
        fromJson: (json) => (json as List)
            .map((item) => Order.fromJson(item))
            .toList(),
        toJson: (orders) => orders.map((o) => o.toJson()).toList(),
      );

      state = state.copyWith(
        orders: orders,
        isLoading: false,
      );

      // Track analytics
      await _analytics.logEvent(
        name: 'orders_loaded',
        parameters: {'count': orders.length},
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Crea una nueva orden
  Future<void> createOrder({
    required int resourceId, // Cambiado para usar resourceId (mesa, recurso, etc.)
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final order = await _repository.createOrder(
        resourceId: resourceId,
      );

      state = state.copyWith(
        currentOrder: order,
        orders: [...state.orders, order],
        isLoading: false,
      );

      // Invalidar caché
      await _cacheManager.invalidate('orders_list');

      // Track analytics
      await _analytics.logEvent(
        name: 'order_created',
        parameters: {
          'order_id': order.id,
          'resource_id': resourceId,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to create order: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Establece una orden como actual
  void setCurrentOrder(Order order) {
    state = state.copyWith(currentOrder: order);

    _analytics.logEvent(
      name: 'order_selected',
      parameters: {'order_id': order.id},
    );
  }

  /// Limpia la orden actual
  void clearCurrentOrder() {
    state = state.copyWith(clearCurrentOrder: true);
  }

  /// Agrega un item a la orden actual
  Future<void> addItemToCurrentOrder({
    required int productId,
    required int quantity,
  }) async {
    if (state.currentOrder == null) {
      state = state.copyWith(error: 'No hay orden activa');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.addOrderItem(
        resourceId: state.currentOrder!.resourceId ?? state.currentOrder!.id, // Usar resourceId
        productId: productId,
        quantity: quantity,
      );

      // Recargar orden
      final updatedOrder = await _repository.getOrder(state.currentOrder!.id);
      state = state.copyWith(
        currentOrder: updatedOrder,
        isLoading: false,
      );

      // Invalidar caché
      await _cacheManager.invalidate('orders_list');

      // Track analytics
      await _analytics.logEvent(
        name: 'item_added_to_order',
        parameters: {
          'order_id': state.currentOrder!.id,
          'product_id': productId,
          'quantity': quantity,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to add item: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Agrega un modificador a un item
  Future<void> addModifierToItem({
    required int itemId,
    required int modifierId,
    String? customText,
  }) async {
    if (state.currentOrder == null) {
      state = state.copyWith(error: 'No hay orden activa');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.addOrderItemModifier(
        orderId: state.currentOrder!.id,
        itemId: itemId,
        modifierId: modifierId,
        customText: customText,
      );

      // Recargar orden
      final updatedOrder = await _repository.getOrder(state.currentOrder!.id);
      state = state.copyWith(
        currentOrder: updatedOrder,
        isLoading: false,
      );

      // Track analytics
      await _analytics.logEvent(
        name: 'modifier_added',
        parameters: {
          'order_id': state.currentOrder!.id,
          'item_id': itemId,
          'modifier_id': modifierId,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to add modifier: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Paga la orden actual
  Future<void> payCurrentOrder({
    required PaymentMethod method,
    bool generateInvoice = false,
    DateTime? occurredAt,
  }) async {
    if (state.currentOrder == null) {
      state = state.copyWith(error: 'No hay orden activa');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final paidOrder = await _repository.payOrder(
        orderId: state.currentOrder!.id,
        paymentMethod: method,
        generateInvoice: generateInvoice,
        occurredAt: occurredAt,
      );

      // Actualizar en la lista
      final orders = state.orders.map((o) {
        return o.id == paidOrder.id ? paidOrder : o;
      }).toList();

      state = state.copyWith(
        currentOrder: paidOrder,
        orders: orders,
        isLoading: false,
      );

      // Invalidar caché
      await _cacheManager.invalidate('orders_list');

      // Track analytics
      await _analytics.logEvent(
        name: 'order_paid',
        parameters: {
          'order_id': paidOrder.id,
          'payment_method': method.value,
          'total_amount': paidOrder.totalAmount,
          'generate_invoice': generateInvoice,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to pay order: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Divide la cuenta actual
  Future<void> splitCurrentOrder({
    required int splitCount,
    required SplitType type,
  }) async {
    if (state.currentOrder == null) {
      state = state.copyWith(error: 'No hay orden activa');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final split = await _repository.splitOrder(
        orderId: state.currentOrder!.id,
        splitCount: splitCount,
        type: type,
      );

      state = state.copyWith(
        currentSplit: split,
        isLoading: false,
      );

      // Track analytics
      await _analytics.logEvent(
        name: 'order_split',
        parameters: {
          'order_id': state.currentOrder!.id,
          'split_count': splitCount,
          'split_type': type.name,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to split order: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Paga una división de la cuenta
  Future<void> paySplitPayment({
    required int splitNumber,
    required String paymentMethod,
  }) async {
    if (state.currentOrder == null || state.currentSplit == null) {
      state = state.copyWith(error: 'No hay división de cuenta activa');
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.paySplitOrder(
        orderId: state.currentOrder!.id,
        splitId: state.currentSplit!.id,
        splitNumber: splitNumber,
        paymentMethod: paymentMethod,
      );

      // Recargar resumen de división
      final updatedSplit = await _repository.getSplitSummary(
        state.currentOrder!.id,
      );

      state = state.copyWith(
        currentSplit: updatedSplit,
        isLoading: false,
      );

      // Track analytics
      await _analytics.logEvent(
        name: 'split_payment_completed',
        parameters: {
          'order_id': state.currentOrder!.id,
          'split_number': splitNumber,
          'payment_method': paymentMethod,
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      await _analytics.logError(
        error: 'Failed to pay split: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _webSocket.disconnect();
    super.dispose();
  }
}

/// Provider del notifier
final orderProvider =
    StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  final cacheManager = ref.watch(cacheManagerProvider);
  final analytics = ref.watch(analyticsServiceProvider);
  final webSocket = ref.watch(webSocketClientProvider);

  return OrderNotifier(repository, cacheManager, analytics, webSocket);
});
