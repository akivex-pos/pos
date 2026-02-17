import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/table_provider.dart';
import '../../../models/akivex/table.dart';
import 'order_screen.dart';

class TablesDashboardScreen extends ConsumerStatefulWidget {
  const TablesDashboardScreen({super.key});

  @override
  ConsumerState<TablesDashboardScreen> createState() =>
      _TablesDashboardScreenState();
}

class _TablesDashboardScreenState
    extends ConsumerState<TablesDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tableProvider.notifier).loadTables();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tableState = ref.watch(tableProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(tableProvider.notifier).loadTables();
            },
          ),
        ],
      ),
      body: tableState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tableState.error != null
              ? _buildError(tableState.error!)
              : _buildContent(tableState),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTableDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Mesa'),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error: $error',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ref.read(tableProvider.notifier).loadTables();
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TableState state) {
    if (state.tables.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        _buildStats(state),
        const Divider(height: 1),
        Expanded(child: _buildTablesGrid(state.tables)),
      ],
    );
  }

  Widget _buildStats(TableState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Row(
        children: [
          _buildStatCard(
            'Disponibles',
            state.availableTables.length,
            Colors.green,
            Icons.check_circle,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Ocupadas',
            state.occupiedTables.length,
            Colors.red,
            Icons.restaurant,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Reservadas',
            state.reservedTables.length,
            Colors.orange,
            Icons.event,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTablesGrid(List<RestaurantTable> tables) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return _TableCard(
          table: table,
          onTap: () => _openTable(table),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.table_restaurant,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No hay mesas configuradas',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega tu primera mesa',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddTableDialog,
            icon: const Icon(Icons.add),
            label: const Text('Agregar Mesa'),
          ),
        ],
      ),
    );
  }

  void _openTable(RestaurantTable table) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantOrderScreen(tableId: table.id),
      ),
    ).then((_) {
      // Refrescar mesas al volver
      ref.read(tableProvider.notifier).loadTables();
    });
  }

  void _showAddTableDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddTableDialog(),
    ).then((result) {
      if (result == true) {
        ref.read(tableProvider.notifier).loadTables();
      }
    });
  }
}

class _TableCard extends StatelessWidget {
  final RestaurantTable table;
  final VoidCallback onTap;

  const _TableCard({
    required this.table,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor(table.status);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.table_restaurant,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                'Mesa ${table.number}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                table.status.displayName,
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${table.capacity} personas',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.available:
        return Colors.green;
      case TableStatus.occupied:
        return Colors.red;
      case TableStatus.reserved:
        return Colors.orange;
    }
  }
}

class _AddTableDialog extends StatefulWidget {
  @override
  State<_AddTableDialog> createState() => _AddTableDialogState();
}

class _AddTableDialogState extends State<_AddTableDialog> {
  final _numberController = TextEditingController();
  final _capacityController = TextEditingController(text: '4');

  @override
  void dispose() {
    _numberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva Mesa'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _numberController,
            decoration: const InputDecoration(
              labelText: 'Número de mesa',
              hintText: 'Ej: 1, A1, VIP-1',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _capacityController,
            decoration: const InputDecoration(
              labelText: 'Capacidad',
              hintText: 'Número de personas',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            // TODO: Implementar creación de mesa
            Navigator.pop(context, true);
          },
          child: const Text('Crear'),
        ),
      ],
    );
  }
}
