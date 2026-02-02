import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_service.dart';
import 'models/pos_transaction.dart';
import 'models/auth_user.dart';
import 'services/auth_service.dart';
import 'utils/cop_formatter.dart';

class CheckoutScreen extends StatefulWidget {
  final String contextLabel; // Ej: "Mesa 4", "Venta rápida", "Servicio 001"
  final int? tableId;
  final int? orderId;

  const CheckoutScreen({
    super.key,
    required this.contextLabel,
    this.tableId,
    this.orderId,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ApiService apiService = ApiService();

  PosTransaction? _tx;
  bool _isLoading = true;
  bool _isPaying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  bool _canCharge(CurrentUser? user) {
    if (user == null) return false;
    final roleName = user.role.name;
    // ADMIN ve todo y puede cobrar; CASHIER también puede cobrar
    if (roleName == 'ADMIN' || roleName == 'CASHIER') return true;
    // cualquier otro rol (MESERO, etc.) NO puede cobrar
    return false;
  }

  Future<void> _loadTransaction() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      PosTransaction? tx;
      if (widget.tableId != null) {
        tx = await apiService.getActiveTransactionForTable(widget.tableId!);
      } else if (widget.orderId != null) {
        tx = await apiService.getTransactionByOrderId(widget.orderId!);
      }
      setState(() => _tx = tx);
    } on DioException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showPaymentSheet() async {
    if (_tx == null || _tx!.isPaid) return;

    final method = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Seleccionar método de pago',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.payments),
                title: const Text('Efectivo'),
                onTap: () => Navigator.pop(ctx, 'CASH'),
              ),
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('Tarjeta'),
                onTap: () => Navigator.pop(ctx, 'CARD'),
              ),
              ListTile(
                leading: const Icon(Icons.account_balance),
                title: const Text('Transferencia'),
                onTap: () => Navigator.pop(ctx, 'TRANSFER'),
              ),
            ],
          ),
        );
      },
    );

    if (method == null) return;

    await _pay(method);
  }

  Future<void> _pay(String method) async {
    if (_tx == null) return;
    setState(() {
      _isPaying = true;
      _error = null;
    });
    try {
      final paidTx = await apiService.payTransaction(
        orderId: _tx!.id,
        method: method,
      );
      setState(() => _tx = paidTx);
    } on DioException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final CurrentUser? user = auth.currentUser;
    final canCharge = _canCharge(user);
    final tx = _tx;

    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout · ${widget.contextLabel}'),
        actions: [
          if (tx != null && tx.isPaid)
            IconButton(
              icon: const Icon(Icons.print),
              tooltip: 'Imprimir / Compartir',
              onPressed: () {
                // TODO: integrar impresión / compartir
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : tx == null
          ? const Center(
        child: Text('No hay transacción activa.'),
      )
          : Column(
        children: [
          _HeaderArea(transaction: tx),
          const Divider(),
          Expanded(child: _ItemsArea(transaction: tx)),
          const Divider(),
          _TotalsArea(transaction: tx),
          const SizedBox(height: 8),
          _ActionsArea(
            transaction: tx,
            isPaying: _isPaying,
            canCharge: canCharge,
            onPay: _showPaymentSheet,
            onClose: () => Navigator.pop(context, tx),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// Header genérico: empresa + estado + contexto
class _HeaderArea extends StatelessWidget {
  final PosTransaction transaction;

  const _HeaderArea({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final statusColor = transaction.isPaid ? Colors.green : Colors.orange;
    final statusText = transaction.isPaid ? 'PAGADO' : 'PENDIENTE';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            transaction.isPaid ? Icons.check_circle : Icons.receipt_long,
            color: statusColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transacción #${transaction.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Creada: ${transaction.createdAt}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (transaction.isPaid && transaction.paidAt != null)
                  Text(
                    'Pagada: ${transaction.paidAt}',
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsArea extends StatelessWidget {
  final PosTransaction transaction;

  const _ItemsArea({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final items = transaction.items;
    if (items.isEmpty) {
      return const Center(
        child: Text('Sin ítems en la transacción.'),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          dense: true,
          title: Text(item.description),
          subtitle: Text(
            'Cantidad: ${item.quantity} · '
                'Precio: ${CopFormatter.format(item.unitPrice)}',
          ),
          trailing: Text(
            CopFormatter.format(item.lineTotal),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }
}

class _TotalsArea extends StatelessWidget {
  final PosTransaction transaction;

  const _TotalsArea({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'Subtotal: ${CopFormatter.format(transaction.subtotal)}',
          ),
          if (transaction.tax > 0)
            Text(
              'Impuestos: ${CopFormatter.format(transaction.tax)}',
            ),
          const SizedBox(height: 4),
          Text(
            'TOTAL: ${CopFormatter.format(transaction.total)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsArea extends StatelessWidget {
  final PosTransaction transaction;
  final bool isPaying;
  final bool canCharge;
  final VoidCallback onPay;
  final VoidCallback onClose;

  const _ActionsArea({
    required this.transaction,
    required this.isPaying,
    required this.canCharge,
    required this.onPay,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // Si ya está pagada: todos los roles pueden cerrar/ver recibo
    if (transaction.isPaid) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onClose,
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      );
    }

    // Si NO está pagada:
    // - ADMIN y CASHIER ven botón "Cobrar".
    // - MESERO/otros NO ven botón de cobro (solo revisan la cuenta).
    if (!canCharge) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Solo caja puede procesar el pago.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: isPaying ? null : onPay,
              child: isPaying
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Cobrar'),
            ),
          ),
        ],
      ),
    );
  }
}
