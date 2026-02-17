import '../../core/network/api_client.dart';
import '../../models/akivex/order.dart';
import '../../models/akivex/order_split.dart';

/// Repositorio para gestión de órdenes
abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<Order> getOrder(int id);
  Future<Order> createOrder({required int resourceId}); // Cambiado para usar resourceId
  Future<Order> updateOrder(int id, Order order);
  Future<OrderItem> addOrderItem({
    required int resourceId, // Cambiado de orderId a resourceId
    required int productId,
    required int quantity,
  });
  Future<OrderItemModifier> addOrderItemModifier({
    required int orderId,
    required int itemId,
    required int modifierId,
    String? customText,
  });
  Future<Order> payOrder({
    required int orderId,
    required PaymentMethod paymentMethod,
    bool generateInvoice = false,
    DateTime? occurredAt,
  });
  Future<OrderSplit> splitOrder({
    required int orderId,
    required int splitCount,
    required SplitType type,
  });
  Future<OrderSplitPayment> paySplitOrder({
    required int orderId,
    required int splitId,
    required int splitNumber,
    required String paymentMethod,
  });
  Future<OrderSplit> getSplitSummary(int orderId);
}

class OrderRepositoryImpl implements OrderRepository {
  final ApiClient _apiClient;

  OrderRepositoryImpl(this._apiClient);

  @override
  Future<List<Order>> getOrders() async {
    final response = await _apiClient.get('/orders');
    return (response.data as List)
        .map((json) => Order.fromJson(json))
        .toList();
  }

  @override
  Future<Order> getOrder(int id) async {
    final response = await _apiClient.get('/orders/$id');
    return Order.fromJson(response.data);
  }

  @override
  Future<Order> createOrder({
    required int resourceId,
  }) async {
    // Endpoint corregido según auditoría: POST /api/orders/resource/{resourceId}
    final response = await _apiClient.post(
      '/api/orders/resource/$resourceId',
      data: {},
    );
    return Order.fromJson(response.data);
  }

  @override
  Future<Order> updateOrder(int id, Order order) async {
    final response = await _apiClient.put(
      '/orders/$id',
      data: order.toJson(),
    );
    return Order.fromJson(response.data);
  }

  @override
  Future<OrderItem> addOrderItem({
    required int resourceId, // Cambiado de orderId a resourceId
    required int productId,
    required int quantity,
  }) async {
    // Endpoint corregido para usar resourceId
    final response = await _apiClient.post(
      '/orders/resource/$resourceId/items',
      data: {
        'productId': productId,
        'quantity': quantity,
      },
    );
    return OrderItem.fromJson(response.data);
  }

  @override
  Future<OrderItemModifier> addOrderItemModifier({
    required int orderId,
    required int itemId,
    required int modifierId,
    String? customText,
  }) async {
    final response = await _apiClient.post(
      '/orders/$orderId/items/$itemId/modifiers',
      data: {
        'modifierId': modifierId,
        'customText': customText,
      },
    );
    return OrderItemModifier.fromJson(response.data);
  }

  @override
  Future<Order> payOrder({
    required int orderId,
    required PaymentMethod paymentMethod,
    bool generateInvoice = false,
    DateTime? occurredAt,
  }) async {
    // Método HTTP corregido: PATCH en lugar de POST
    // Parámetros como query params según auditoría
    final queryParams = {
      'method': paymentMethod.value,
      'generateInvoice': generateInvoice.toString(),
      if (occurredAt != null) 'occurredAt': occurredAt.toIso8601String(),
    };
    
    final response = await _apiClient.patch(
      '/orders/$orderId/pay',
      queryParameters: queryParams,
    );
    return Order.fromJson(response.data);
  }

  @override
  Future<OrderSplit> splitOrder({
    required int orderId,
    required int splitCount,
    required SplitType type,
  }) async {
    final response = await _apiClient.post('/orders/$orderId/split', data: {
      'splitCount': splitCount,
      'type': type.value,
    });
    return OrderSplit.fromJson(response.data);
  }

  @override
  Future<OrderSplitPayment> paySplitOrder({
    required int orderId,
    required int splitId,
    required int splitNumber,
    required String paymentMethod,
  }) async {
    final response = await _apiClient.post(
      '/orders/$orderId/split/$splitId/pay',
      data: {
        'splitNumber': splitNumber,
        'paymentMethod': paymentMethod,
      },
    );
    return OrderSplitPayment.fromJson(response.data);
  }

  @override
  Future<OrderSplit> getSplitSummary(int orderId) async {
    final response = await _apiClient.get('/orders/$orderId/split/summary');
    return OrderSplit.fromJson(response.data);
  }
}
