import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../data/repositories/table_repository.dart';
import '../../models/akivex/table.dart';

/// Estado de mesas
class TableState {
  final List<RestaurantTable> tables;
  final bool isLoading;
  final String? error;

  const TableState({
    this.tables = const [],
    this.isLoading = false,
    this.error,
  });

  TableState copyWith({
    List<RestaurantTable>? tables,
    bool? isLoading,
    String? error,
  }) {
    return TableState(
      tables: tables ?? this.tables,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Mesas disponibles
  List<RestaurantTable> get availableTables =>
      tables.where((t) => t.status == TableStatus.available).toList();

  /// Mesas ocupadas
  List<RestaurantTable> get occupiedTables =>
      tables.where((t) => t.status == TableStatus.occupied).toList();

  /// Mesas reservadas
  List<RestaurantTable> get reservedTables =>
      tables.where((t) => t.status == TableStatus.reserved).toList();
}

/// Notifier para gestión de mesas
class TableNotifier extends StateNotifier<TableState> {
  final TableRepository _repository;

  TableNotifier(this._repository) : super(const TableState());

  /// Carga todas las mesas
  Future<void> loadTables() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final tables = await _repository.getTables();
      state = state.copyWith(
        tables: tables,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Refresca una mesa específica
  Future<void> refreshTable(int tableId) async {
    try {
      final table = await _repository.getTable(tableId);
      final tables = state.tables.map((t) {
        return t.id == tableId ? table : t;
      }).toList();

      state = state.copyWith(tables: tables);
    } catch (e) {
      // No lanzar error, solo no actualizar
    }
  }

  /// Crea una nueva mesa
  Future<RestaurantTable> createTable(RestaurantTable table) async {
    final created = await _repository.createTable(table);
    state = state.copyWith(
      tables: [...state.tables, created],
    );
    return created;
  }

  /// Actualiza una mesa
  Future<RestaurantTable> updateTable(int id, RestaurantTable table) async {
    final updated = await _repository.updateTable(id, table);
    final tables = state.tables.map((t) {
      return t.id == id ? updated : t;
    }).toList();

    state = state.copyWith(tables: tables);
    return updated;
  }

  /// Elimina una mesa
  Future<void> deleteTable(int id) async {
    await _repository.deleteTable(id);
    state = state.copyWith(
      tables: state.tables.where((t) => t.id != id).toList(),
    );
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider del notifier
final tableProvider =
    StateNotifierProvider<TableNotifier, TableState>((ref) {
  final repository = ref.watch(tableRepositoryProvider);
  return TableNotifier(repository);
});
