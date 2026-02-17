import '../../core/network/api_client.dart';
import '../../models/akivex/kitchen_order.dart';

/// Repositorio para gestión de comandas de cocina
abstract class KitchenRepository {
  Future<KitchenOrder> sendToKitchen({
    required int orderId,
    required KitchenStation station,
    String? notes,
  });
  Future<KitchenOrder> updateKitchenOrderStatus({
    required int kitchenOrderId,
    required KitchenStatus status,
  });
  Future<List<KitchenOrder>> getKitchenOrders({
    KitchenStation? station,
    KitchenStatus? status,
  });
}

class KitchenRepositoryImpl implements KitchenRepository {
  final ApiClient _apiClient;

  KitchenRepositoryImpl(this._apiClient);

  @override
  Future<KitchenOrder> sendToKitchen({
    required int orderId,
    required KitchenStation station,
    String? notes,
  }) async {
    final response = await _apiClient.post(
      '/orders/$orderId/send-to-kitchen',
      data: {
        'station': station.value,
        'notes': notes,
      },
    );
    return KitchenOrder.fromJson(response.data);
  }

  @override
  Future<KitchenOrder> updateKitchenOrderStatus({
    required int kitchenOrderId,
    required KitchenStatus status,
  }) async {
    final response = await _apiClient.put(
      '/kitchen-orders/$kitchenOrderId/status',
      data: {'status': status.value},
    );
    return KitchenOrder.fromJson(response.data);
  }

  @override
  Future<List<KitchenOrder>> getKitchenOrders({
    KitchenStation? station,
    KitchenStatus? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (station != null) queryParams['station'] = station.value;
    if (status != null) queryParams['status'] = status.value;

    final response = await _apiClient.get(
      '/kitchen-orders',
      queryParameters: queryParams,
    );
    return (response.data as List)
        .map((json) => KitchenOrder.fromJson(json))
        .toList();
  }
}
