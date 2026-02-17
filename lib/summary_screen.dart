import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Para formateo de moneda

import 'api_service.dart';
import 'models/auth_user.dart';
import 'services/auth_service.dart';
import 'main.dart'; 
// import 'widgets/checkout_modal.dart'; // LEGACY - No usado en AKIVEX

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

  Future<void> _processPayment(String method, Map<String, dynamic>? billingData) async {
    debugPrint('[SummaryScreen] -> Intento de pago con método: $method');
    // Aquí podrías enviar billingData al backend si el endpoint lo soporta
    setState(() => _isLoading = true);
    try {
      await apiService.payAndCloseOrder(widget.orderId, method);
      if (!mounted) return;
      debugPrint('[SummaryScreen] -> Pago exitoso.');
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('[SummaryScreen] -> ERROR durante el pago: ${e.toString()}');
      _showError('Error al procesar el pago: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showPaymentDialog(double totalAmount) {
    if (_noActiveOrder || _orderDetails == null) return;

    // LEGACY - Usar SplitPaymentDialog de AKIVEX en su lugar
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Método de Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Efectivo'),
              onTap: () {
                Navigator.pop(context);
                _processPayment('CASH', null);
              },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Tarjeta'),
              onTap: () {
                Navigator.pop(context);
                _processPayment('CARD', null);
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
    final canPay = auth.currentUser?.canPayOrders ?? false;
    final currencyFormat = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

    final details = _orderDetails;
    final List<dynamic> items = (details?['items'] as List<dynamic>?) ?? const [];
    
    // Usamos el total que viene del backend
    final double totalAmount = (details?['total'] as num?)?.toDouble() ?? 0.0;
    
    // Validación para habilitar el botón
    final bool isOrderValid = items.isNotEmpty && totalAmount > 0;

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
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index] as Map<String, dynamic>;

                      // Mapeo directo según tu JSON
                      final String productName = item['productName'] ?? 'Producto sin nombre';
                      final int quantity = (item['quantity'] as num?)?.toInt() ?? 0;
                      final double price = (item['price'] as num?)?.toDouble() ?? 0.0;
                      final int? itemId = item['id'] as int?;

                      // Cálculo local del subtotal
                      final double subtotal = price * quantity;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$quantity x ${currencyFormat.format(price)}',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    currencyFormat.format(subtotal),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  if (itemId != null)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _removeItem(itemId),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1, thickness: 1),
                Container(
                  padding: const EdgeInsets.all(20.0),
                  color: Theme.of(context).cardColor,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL A PAGAR:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(
                            currencyFormat.format(totalAmount),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (canPay && !_noActiveOrder)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isOrderValid ? () => _showPaymentDialog(totalAmount) : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isOrderValid ? Colors.green : Colors.grey,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('PAGAR CUENTA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
