import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/kitchen_provider.dart';
import '../../../models/akivex/kitchen_order.dart';
import 'dart:async';

class KitchenScreen extends ConsumerStatefulWidget {
  final KitchenStation? station;

  const KitchenScreen({super.key, this.station});

  @override
  ConsumerState<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends ConsumerState<KitchenScreen> {
  Timer? _refreshTimer;
  KitchenStation? _selectedStation;

  @override
  void initState() {
    super.initState();
    _selectedStation = widget.station;
    _loadOrders();
    
    // Auto-refresh cada 10 segundos
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _loadOrders(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _loadOrders() {
    ref.read(kitchenProvider.notifier).loadKitchenOrders(
          station: _selectedStation,
          status: KitchenStatus.pending,
        );
  }

  @override
  Widget build(BuildContext context) {
    final kitchenState = ref.watch(kitchenProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedStation != null
              ? 'Cocina - ${_selectedStation!.displayName}'
              : 'Cocina - Todas las estaciones',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showStationFilter,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
          ),
        ],
      ),
      body: kitchenState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : kitchenState.error != null
              ? _buildError(kitchenState.error!)
              : _buildContent(kitchenState),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadOrders,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(KitchenState state) {
    if (state.orders.isEmpty) {
      return _buildEmptyState();
    }

    // Agrupar por estado
    final pending = state.getOrdersByStatus(KitchenStatus.pending);
    final preparing = state.getOrdersByStatus(KitchenStatus.preparing);
    final ready = state.getOrdersByStatus(KitchenStatus.ready);

    return Row(
      children: [
        Expanded(
          child: _buildColumn(
            'Pendientes',
            pending,
            Colors.orange,
            KitchenStatus.preparing,
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _buildColumn(
            'Preparando',
            preparing,
            Colors.blue,
            KitchenStatus.ready,
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _buildColumn(
            'Listos',
            ready,
            Colors.green,
            KitchenStatus.delivered,
          ),
        ),
      ],
    );
  }

  Widget _buildColumn(
    String title,
    List<KitchenOrder> orders,
    Color color,
    KitchenStatus nextStatus,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: color.withOpacity(0.1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, color: color, size: 12),
              const SizedBox(width: 8),
              Text(
                '$title (${orders.length})',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Text(
                    'No hay órdenes',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    return _KitchenOrderCard(
                      order: orders[index],
                      color: color,
                      nextStatus: nextStatus,
                      onStatusChange: (orderId, status) {
                        ref
                            .read(kitchenProvider.notifier)
                            .updateOrderStatus(
                              kitchenOrderId: orderId,
                              status: status,
                            );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, size: 64, color: Colors.green[300]),
          const SizedBox(height: 16),
          const Text(
            '¡Todo listo!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'No hay órdenes pendientes',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _showStationFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrar por estación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Todas las estaciones'),
              leading: Radio<KitchenStation?>(
                value: null,
                groupValue: _selectedStation,
                onChanged: (value) {
                  setState(() => _selectedStation = value);
                  Navigator.pop(context);
                  _loadOrders();
                },
              ),
            ),
            ...KitchenStation.values.map((station) {
              return ListTile(
                title: Text(station.displayName),
                leading: Radio<KitchenStation?>(
                  value: station,
                  groupValue: _selectedStation,
                  onChanged: (value) {
                    setState(() => _selectedStation = value);
                    Navigator.pop(context);
                    _loadOrders();
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _KitchenOrderCard extends StatelessWidget {
  final KitchenOrder order;
  final Color color;
  final KitchenStatus nextStatus;
  final Function(int, KitchenStatus) onStatusChange;

  const _KitchenOrderCard({
    required this.order,
    required this.color,
    required this.nextStatus,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Orden #${order.orderId}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _getTimeAgo(order.sentAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.restaurant, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    order.station.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            if (order.notes != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.yellow[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.yellow[700]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note, size: 16, color: Colors.yellow[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.notes!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.yellow[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => onStatusChange(order.id, nextStatus),
                icon: Icon(_getNextStatusIcon(nextStatus)),
                label: Text(_getNextStatusText(nextStatus)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    return '${diff.inHours}h ${diff.inMinutes % 60}m';
  }

  IconData _getNextStatusIcon(KitchenStatus status) {
    switch (status) {
      case KitchenStatus.preparing:
        return Icons.play_arrow;
      case KitchenStatus.ready:
        return Icons.check;
      case KitchenStatus.delivered:
        return Icons.done_all;
      default:
        return Icons.arrow_forward;
    }
  }

  String _getNextStatusText(KitchenStatus status) {
    switch (status) {
      case KitchenStatus.preparing:
        return 'Comenzar';
      case KitchenStatus.ready:
        return 'Marcar Listo';
      case KitchenStatus.delivered:
        return 'Entregar';
      default:
        return 'Siguiente';
    }
  }
}
