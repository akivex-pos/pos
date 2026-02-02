import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_service.dart';
import 'models/auth_user.dart';
import 'services/auth_service.dart';
import 'utils/cop_formatter.dart';

class SummaryScreen extends StatefulWidget {
  final int orderId;
  final int tableId;

  const SummaryScreen({
    super.key,
    required this.orderId,
    required this.tableId,
  });

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final ApiService apiService = ApiService();
  Map<String, dynamic>? _orderDetails;
  bool _isLoading = true;
  bool _noActiveOrder = false;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      _isLoading = true;
      _noActiveOrder = false;
    });
    try {
      final data = await apiService.getOrderDetails(widget.tableId);
      setState(() => _orderDetails = data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        setState(() {
          _orderDetails = null;
          _noActiveOrder = true;
        });
      } else {
        _showError('Error al cargar detalles de la orden: $e');
      }
    } catch (e) {
      _showError('Error al cargar detalles de la orden: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _processPayment(String method) async {
    debugPrint('[SummaryScreen] -> Intento de pago con método: $method');
    setState(() => _isLoading = true);
    try {
      await apiService.payAndCloseOrder(widget.orderId, method);
      if (!mounted) return;
      debugPrint('[SummaryScreen] -> Pago exitoso.');
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint(
        '[SummaryScreen] -> ERROR durante el pago: ${e.toString()}',
      );
      _showError('Error al procesar el pago: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPaymentDialog() {
    if (_noActiveOrder || _orderDetails == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seleccionar Método de Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Efectivo'),
              onTap: () {
                Navigator.pop(ctx);
                _processPayment('CASH');
              },
            ),
            ListTile(
              title: const Text('Tarjeta'),
              onTap: () {
                Navigator.pop(ctx);
                _processPayment('CARD');
              },
            ),
            ListTile(
              title: const Text('Transferencia'),
              onTap: () {
                Navigator.pop(ctx);
                _processPayment('TRANSFERENCIA');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeItem(int itemId) async {
    try {
      await apiService.removeItemFromOrder(widget.tableId, itemId);
      await _loadOrderDetails();
    } catch (e) {
      _showError('Error al eliminar ítem: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: scheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final canPayRole = auth.currentUser?.canPayOrders ?? false;
    debugPrint(
      '[SummaryScreen] -> Construyendo UI. ¿Puede pagar?: $canPayRole',
    );

    final details = _orderDetails;
    final List<dynamic> items =
        (details?['items'] as List<dynamic>?) ?? const [];

    // Total desde backend (totalAmount o totalVentaCompleta)
    final totalAmountRaw =
        details?['totalAmount'] ?? details?['totalVentaCompleta'];
    double totalFromBackend = 0.0;
    if (totalAmountRaw is num) {
      totalFromBackend = totalAmountRaw.toDouble();
    }

    // Total calculado por ítems (fallback)
    final double totalFromItems = items.fold<double>(0.0, (sum, itemRaw) {
      final item = itemRaw as Map<String, dynamic>;
      final subtotalRaw = item['subtotal'];
      if (subtotalRaw is num) {
        return sum + subtotalRaw.toDouble();
      }

      final quantityRaw = item['quantity'];
      final int quantity = quantityRaw is num
          ? quantityRaw.toInt()
          : int.tryParse(quantityRaw?.toString() ?? '0') ?? 0;

      // Preferir priceAtMoment, si no, product.price, si no, price
      final productMap = item['product'] as Map<String, dynamic>?;
      final priceRaw = item['priceAtMoment'] ??
          productMap?['price'] ??
          item['price'];

      final double price = priceRaw is num
          ? priceRaw.toDouble()
          : double.tryParse(priceRaw?.toString() ?? '0') ?? 0.0;

      return sum + price * quantity;
    });

    final double total =
    totalFromBackend > 0 ? totalFromBackend : totalFromItems;

    // Botón pagar solo si hay ítems y total > 0, además de permiso de rol
    final bool canPay = canPayRole && items.isNotEmpty && total > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen de Cuenta')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _noActiveOrder
          ? const Center(
        child: Text(
          'No hay orden activa para esta mesa.',
          style: TextStyle(fontSize: 16),
        ),
      )
          : details == null
          ? const Center(
        child: Text('No se pudo cargar la orden.'),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item =
                items[index] as Map<String, dynamic>;

                // Nombre: preferir productName del backend
                final productMap =
                item['product'] as Map<String, dynamic>?;
                final String productName =
                (item['productName'] ??
                    productMap?['name'] ??
                    'Producto')
                    .toString();

                // Cantidad
                final quantityRaw = item['quantity'];
                final int quantity = quantityRaw is num
                    ? quantityRaw.toInt()
                    : int.tryParse(
                  quantityRaw?.toString() ?? '0',
                ) ??
                    0;

                // Precio unitario: preferir priceAtMoment, luego price del producto,
                // o price directo, para alinearnos con el JSON que comentaste.
                final priceRaw = item['priceAtMoment'] ??
                    productMap?['price'] ??
                    item['price'];
                final double unitPrice = priceRaw is num
                    ? priceRaw.toDouble()
                    : double.tryParse(
                  priceRaw?.toString() ?? '0',
                ) ??
                    0.0;

                // Subtotal: usar subtotal del backend si viene, si no calcular price * quantity
                final subtotalRaw = item['subtotal'];
                final double subtotal = subtotalRaw is num
                    ? subtotalRaw.toDouble()
                    : unitPrice * quantity;

                final int? itemId = item['id'] as int?;

                return ListTile(
                  title: Text(productName),
                  subtitle: Text(
                    'Cantidad: $quantity  •  '
                        'Subtotal: ${CopFormatter.format(subtotal)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        CopFormatter.format(unitPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (itemId != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Eliminar ítem',
                          onPressed: () =>
                              _removeItem(itemId),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'TOTAL:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Text(
                  CopFormatter.format(total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          if (!_noActiveOrder)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: canPay ? _showPaymentDialog : null,
                style: ElevatedButton.styleFrom(
                  minimumSize:
                  const Size(double.infinity, 50),
                ),
                child: const Text('PAGAR CUENTA'),
              ),
            ),
        ],
      ),
    );
  }
}
