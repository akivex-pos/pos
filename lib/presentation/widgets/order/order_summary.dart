import 'package:flutter/material.dart';
import '../../../models/akivex/order.dart';
import '../../../utils/currency_formatter.dart';

class OrderSummary extends StatelessWidget {
  final Order? order;
  final Function(OrderItem) onAddModifier;

  const OrderSummary({
    super.key,
    required this.order,
    required this.onAddModifier,
  });

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay orden activa',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 1),
          Expanded(
            child: order!.items.isEmpty
                ? _buildEmptyState()
                : _buildItemsList(),
          ),
          const Divider(height: 1),
          _buildTotal(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Row(
        children: [
          Icon(Icons.receipt, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          Text(
            'Orden #${order!.id}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const Spacer(),
          _buildStatusChip(),
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    String text;

    switch (order!.status) {
      case OrderStatus.abierta:
        color = Colors.orange;
        text = 'Abierta';
        break;
      case OrderStatus.pagada:
        color = Colors.green;
        text = 'Pagada';
        break;
      case OrderStatus.cancelada:
        color = Colors.red;
        text = 'Cancelada';
        break;
    }

    return Chip(
      label: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Agrega productos a la orden',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: order!.items.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = order!.items[index];
        return _OrderItemTile(
          item: item,
          onAddModifier: () => onAddModifier(item),
        );
      },
    );
  }

  Widget _buildTotal(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal:',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                CurrencyFormatter.format(order!.totalAmount),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                CurrencyFormatter.format(order!.totalAmount),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final OrderItem item;
  final VoidCallback onAddModifier;

  const _OrderItemTile({
    required this.item,
    required this.onAddModifier,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        child: Text(
          '${item.quantity}x',
          style: TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        item.productName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        CurrencyFormatter.format(item.priceAtMoment),
        style: TextStyle(color: Colors.grey[600]),
      ),
      trailing: Text(
        CurrencyFormatter.format(item.totalPrice),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      children: [
        if (item.modifiers.isNotEmpty)
          ...item.modifiers.map((mod) => ListTile(
                dense: true,
                leading: const Icon(Icons.add_circle_outline, size: 16),
                title: Text(
                  mod.modifierName,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Text(
                  mod.priceAdjustment >= 0
                      ? '+${CurrencyFormatter.format(mod.priceAdjustment)}'
                      : CurrencyFormatter.format(mod.priceAdjustment),
                  style: TextStyle(
                    fontSize: 14,
                    color: mod.priceAdjustment >= 0
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              )),
        ListTile(
          dense: true,
          leading: const Icon(Icons.add, color: Colors.blue),
          title: const Text(
            'Agregar modificador',
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w500),
          ),
          onTap: onAddModifier,
        ),
      ],
    );
  }
}
