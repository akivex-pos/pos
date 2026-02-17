import 'package:flutter/material.dart';
import '../../../models/akivex/kitchen_order.dart';

class KitchenStationDialog extends StatelessWidget {
  const KitchenStationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            _buildStationsList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(
            Icons.kitchen,
            color: Theme.of(context).primaryColor,
            size: 28,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enviar a Cocina',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Selecciona la estación',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationsList(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: KitchenStation.values.map((station) {
        return _buildStationCard(context, station);
      }).toList(),
    );
  }

  Widget _buildStationCard(BuildContext context, KitchenStation station) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.pop(context, station),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getStationColor(station).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getStationIcon(station),
                  color: _getStationColor(station),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _getStationDescription(station),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getStationIcon(KitchenStation station) {
    switch (station) {
      case KitchenStation.cocina:
        return Icons.restaurant;
      case KitchenStation.bar:
        return Icons.local_bar;
      case KitchenStation.parrilla:
        return Icons.outdoor_grill;
      case KitchenStation.postres:
        return Icons.cake;
      case KitchenStation.ensaladas:
        return Icons.eco;
    }
  }

  Color _getStationColor(KitchenStation station) {
    switch (station) {
      case KitchenStation.cocina:
        return Colors.orange;
      case KitchenStation.bar:
        return Colors.blue;
      case KitchenStation.parrilla:
        return Colors.red;
      case KitchenStation.postres:
        return Colors.pink;
      case KitchenStation.ensaladas:
        return Colors.green;
    }
  }

  String _getStationDescription(KitchenStation station) {
    switch (station) {
      case KitchenStation.cocina:
        return 'Platos principales y guarniciones';
      case KitchenStation.bar:
        return 'Bebidas y cócteles';
      case KitchenStation.parrilla:
        return 'Carnes y asados';
      case KitchenStation.postres:
        return 'Postres y dulces';
      case KitchenStation.ensaladas:
        return 'Ensaladas y entradas frías';
    }
  }
}
