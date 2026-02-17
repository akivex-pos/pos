import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/kitchen_provider.dart';
import '../../../models/akivex/order.dart';
import '../../../models/akivex/product.dart';
import '../../../models/akivex/kitchen_order.dart';
import '../../widgets/order/product_grid.dart';
import '../../widgets/order/order_summary.dart';
import '../../widgets/order/modifier_dialog.dart';
import '../../widgets/order/split_payment_dialog.dart';
import '../../widgets/order/kitchen_station_dialog.dart';

/// Pantalla profesional de gestión de órdenes
class RestaurantOrderScreen extends ConsumerStatefulWidget {
  final int tableId;

  const RestaurantOrderScreen({
    super.key,
    required this.tableId,
  });

  @override
  ConsumerState<RestaurantOrderScreen> createState() =>
      _RestaurantOrderScreenState();
}

class _RestaurantOrderScreenState
    extends ConsumerState<RestaurantOrderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeOrder();
    });
  }

  Future<void> _initializeOrder() async {
    // Cargar productos
    await ref.read(productProvider.notifier).loadProducts();

    // Crear orden si no existe (usando tableId como resourceId)
    final orderState = ref.read(orderProvider);
    if (orderState.currentOrder == null) {
      await ref.read(orderProvider.notifier).createOrder(
            resourceId: widget.tableId,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final productState = ref.watch(productProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.tableId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.kitchen),
            onPressed: _handleSendToKitchen,
            tooltip: 'Enviar a cocina',
          ),
          IconButton(
            icon: const Icon(Icons.call_split),
            onPressed: _handleSplitBill,
            tooltip: 'Dividir cuenta',
          ),
          IconButton(
            icon: const Icon(Icons.payment),
            onPressed: _handlePayment,
            tooltip: 'Pagar',
          ),
        ],
      ),
      body: orderState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                // Lista de productos
                Expanded(
                  flex: 2,
                  child: ProductGrid(
                    products: productState.products,
                    onProductTap: _handleProductTap,
                  ),
                ),
                // Resumen de orden
                Expanded(
                  flex: 1,
                  child: OrderSummary(
                    order: orderState.currentOrder,
                    onAddModifier: _handleAddModifier,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _handleProductTap(Product product) async {
    // Agregar producto a la orden
    await ref.read(orderProvider.notifier).addItemToCurrentOrder(
          productId: product.id,
          quantity: 1,
        );

    // Cargar modificadores del producto
    await ref.read(productProvider.notifier).loadProductModifiers(product.id);

    // Si tiene modificadores, mostrar diálogo
    final modifiers = ref
        .read(productProvider.notifier)
        .getModifiersForProduct(product.id);

    if (modifiers.isNotEmpty && mounted) {
      final orderState = ref.read(orderProvider);
      if (orderState.currentOrder != null &&
          orderState.currentOrder!.items.isNotEmpty) {
        final lastItem = orderState.currentOrder!.items.last;

        await showDialog(
          context: context,
          builder: (context) => ModifierDialog(
            product: product,
            modifiers: modifiers,
            onModifierSelected: (modifierId) {
              ref.read(orderProvider.notifier).addModifierToItem(
                    itemId: lastItem.id,
                    modifierId: modifierId,
                  );
            },
          ),
        );
      }
    }
  }

  Future<void> _handleAddModifier(OrderItem item) async {
    final product = ref
        .read(productProvider)
        .products
        .firstWhere((p) => p.id == item.productId);

    await ref
        .read(productProvider.notifier)
        .loadProductModifiers(product.id);

    final modifiers = ref
        .read(productProvider.notifier)
        .getModifiersForProduct(product.id);

    if (modifiers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este producto no tiene modificadores'),
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => ModifierDialog(
        product: product,
        modifiers: modifiers,
        onModifierSelected: (modifierId) {
          ref.read(orderProvider.notifier).addModifierToItem(
                itemId: item.id,
                modifierId: modifierId,
              );
        },
      ),
    );
  }

  Future<void> _handleSendToKitchen() async {
    final orderState = ref.read(orderProvider);
    if (orderState.currentOrder == null) {
      _showError('No hay orden activa');
      return;
    }

    final station = await showDialog<KitchenStation>(
      context: context,
      builder: (context) => const KitchenStationDialog(),
    );

    if (station != null) {
      await ref.read(kitchenProvider.notifier).sendToKitchen(
            orderId: orderState.currentOrder!.id,
            station: station,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Orden enviada a ${station.displayName}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _handleSplitBill() async {
    final orderState = ref.read(orderProvider);
    if (orderState.currentOrder == null) {
      _showError('No hay orden activa');
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => SplitPaymentDialog(
        order: orderState.currentOrder!,
        onSplit: (splitCount, type) async {
          await ref.read(orderProvider.notifier).splitCurrentOrder(
                splitCount: splitCount,
                type: type,
              );
        },
        onPaySplit: (splitNumber, method) async {
          await ref.read(orderProvider.notifier).paySplitPayment(
                splitNumber: splitNumber,
                paymentMethod: method,
              );
        },
      ),
    );
  }

  Future<void> _handlePayment() async {
    final orderState = ref.read(orderProvider);
    if (orderState.currentOrder == null) {
      _showError('No hay orden activa');
      return;
    }

    final method = await showDialog<PaymentMethod>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Método de pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: PaymentMethod.values.map((m) {
            return ListTile(
              title: Text(_getPaymentMethodName(m)),
              leading: Icon(_getPaymentMethodIcon(m)),
              onTap: () => Navigator.pop(context, m),
            );
          }).toList(),
        ),
      ),
    );

    if (method != null) {
      await ref.read(orderProvider.notifier).payCurrentOrder(
            method: method,
            generateInvoice: false,
          );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pago procesado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  String _getPaymentMethodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.card:
        return 'Tarjeta';
      case PaymentMethod.transferencia:
        return 'Transferencia';
      case PaymentMethod.nequi:
        return 'Nequi';
      case PaymentMethod.daviplata:
        return 'Daviplata';
      case PaymentMethod.bancolombia:
        return 'Bancolombia';
    }
  }

  IconData _getPaymentMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.money;
      case PaymentMethod.card:
        return Icons.credit_card;
      case PaymentMethod.transferencia:
      case PaymentMethod.nequi:
      case PaymentMethod.daviplata:
      case PaymentMethod.bancolombia:
        return Icons.account_balance;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
