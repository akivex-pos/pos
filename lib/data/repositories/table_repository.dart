import '../../core/network/api_client.dart';
import '../../models/akivex/table.dart';

/// Repositorio para gestión de mesas
abstract class TableRepository {
  Future<List<RestaurantTable>> getTables();
  Future<RestaurantTable> getTable(int id);
  Future<RestaurantTable> createTable(RestaurantTable table);
  Future<RestaurantTable> updateTable(int id, RestaurantTable table);
  Future<void> deleteTable(int id);
}

class TableRepositoryImpl implements TableRepository {
  final ApiClient _apiClient;

  TableRepositoryImpl(this._apiClient);

  @override
  Future<List<RestaurantTable>> getTables() async {
    final response = await _apiClient.get('/tables');
    return (response.data as List)
        .map((json) => RestaurantTable.fromJson(json))
        .toList();
  }

  @override
  Future<RestaurantTable> getTable(int id) async {
    final response = await _apiClient.get('/tables/$id');
    return RestaurantTable.fromJson(response.data);
  }

  @override
  Future<RestaurantTable> createTable(RestaurantTable table) async {
    final response = await _apiClient.post(
      '/tables',
      data: table.toJson(),
    );
    return RestaurantTable.fromJson(response.data);
  }

  @override
  Future<RestaurantTable> updateTable(int id, RestaurantTable table) async {
    final response = await _apiClient.put(
      '/tables/$id',
      data: table.toJson(),
    );
    return RestaurantTable.fromJson(response.data);
  }

  @override
  Future<void> deleteTable(int id) async {
    await _apiClient.delete('/tables/$id');
  }
}
