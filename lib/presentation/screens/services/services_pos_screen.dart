import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/product_provider.dart';
import '../../providers/order_provider.dart';
import '../../../models/akivex/product.dart';
import '../../../models/akivex/order.dart';

/// Pantalla POS para SERVICES (Barberías, Spas, Salones)
class ServicesPOSScreen extends ConsumerStatefulWidget {
  const ServicesPOSScreen({super.key});

  @override
  ConsumerState<ServicesPOSScreen> createState() => _ServicesPOSScreenState();
}

class _ServicesPOSScreenState extends ConsumerState<ServicesPOSScreen> {
  final Map<int, ServiceSelection> _selectedServices = {};
  String? _selectedEmployee;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).loadProducts();
    });
  }

  void _addService(Product service) {
    showDialog(
      context: context,
      builder: (context) => _EmployeeSelectionDialog(
        service: service,
        onSelected: (employee) {
          setState(() {
            _selectedServices[service.id] = ServiceSelection(
              service: service,
              employee: employee,
            );
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${service.name} agregado - Empleado: $employee'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _removeService(int serviceId) {
    setState(() {
      _selectedServices.remove(serviceId);
    });
  }

  double _calculateTotal() {
    return _selectedServices.values.fold(
      0,
      (sum, selection) => sum + selection.service.price,
    );
  }

  double _calculateCommission(String employee) {
    final employeeServices = _selectedServices.values
        .where((s) => s.employee == employee)
        .toList();

    final total = employeeServices.fold(
      0.0,
      (sum, selection) => sum + selection.service.price,
    );

    // Comisión del 40%
    return total * 0.4;
  }

  Future<void> _checkout() async {
    if (_selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay servicios seleccionados')),
      );
      return;
    }

    // Crear orden (usando resourceId = 0 para servicios sin recurso específico)
    await ref.read(orderProvider.notifier).createOrder(
          resourceId: 0,
        );

    // Agregar servicios
    for (final selection in _selectedServices.values) {
      await ref.read(orderProvider.notifier).addItemToCurrentOrder(
            productId: selection.service.id,
            quantity: 1,
          );
    }

    // Mostrar diálogo de pago
    if (!mounted) return;
    final method = await _showPaymentDialog();
    if (method == null) return;

    // Pagar
    await ref.read(orderProvider.notifier).payCurrentOrder(
          method: method,
          generateInvoice: false,
        );

    // Mostrar resumen de comisiones
    if (!mounted) return;
    await _showCommissionSummary();

    // Limpiar selección
    setState(() {
      _selectedServices.clear();
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Servicio completado exitosamente')),
    );
  }

  Future<PaymentMethod?> _showPaymentDialog() async {
    return showDialog<PaymentMethod>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Método de Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Efectivo'),
              onTap: () => Navigator.pop(context, PaymentMethod.cash),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Tarjeta'),
              onTap: () => Navigator.pop(context, PaymentMethod.card),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Transferencia'),
              onTap: () => Navigator.pop(context, PaymentMethod.transferencia),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Nequi'),
              onTap: () => Navigator.pop(context, PaymentMethod.nequi),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Daviplata'),
              onTap: () => Navigator.pop(context, PaymentMethod.daviplata),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Bancolombia'),
              onTap: () => Navigator.pop(context, PaymentMethod.bancolombia),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCommissionSummary() async {
    final employees = _selectedServices.values.map((s) => s.employee).toSet();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resumen de Comisiones'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: employees.map((employee) {
            final commission = _calculateCommission(employee);
            return ListTile(
              leading: const Icon(Icons.person),
              title: Text(employee),
              trailing: Text(
                '\$${commission.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            );
          }).toList(),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CERRAR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final services = productState.products
        .where((p) => p.type == ProductType.service)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Servicios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.assessment),
            onPressed: () => _showCommissionReport(),
            tooltip: 'Reporte de comisiones',
          ),
        ],
      ),
      body: Row(
        children: [
          // Lista de servicios
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return _buildServiceCard(service);
              },
            ),
          ),
          // Servicios seleccionados
          Expanded(
            flex: 1,
            child: _buildSelectedServices(),
          ),
        ],
      ),
      bottomNavigationBar: _buildCheckoutBar(),
    );
  }

  Widget _buildServiceCard(Product service) {
    final isSelected = _selectedServices.containsKey(service.id);

    return Card(
      color: isSelected ? Colors.green[50] : null,
      child: InkWell(
        onTap: () => _addService(service),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.content_cut,
                size: 48,
                color: isSelected ? Colors.green : null,
              ),
              const SizedBox(height: 8),
              Text(
                service.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '\$${service.price.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedServices() {
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary,
            child: const Row(
              children: [
                Icon(Icons.list_alt, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Servicios Seleccionados',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _selectedServices.isEmpty
                ? const Center(child: Text('No hay servicios seleccionados'))
                : ListView.builder(
                    itemCount: _selectedServices.length,
                    itemBuilder: (context, index) {
                      final selection = _selectedServices.values.elementAt(index);
                      return ListTile(
                        leading: const Icon(Icons.content_cut),
                        title: Text(selection.service.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('\$${selection.service.price.toStringAsFixed(0)}'),
                            Text(
                              'Empleado: ${selection.employee}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeService(selection.service.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar() {
    final total = _calculateTotal();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total'),
                Text(
                  '\$${total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _selectedServices.isEmpty ? null : _checkout,
            icon: const Icon(Icons.payment),
            label: const Text('COBRAR'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showCommissionReport() {
    // TODO: Implementar reporte completo de comisiones
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reporte de comisiones - Próximamente')),
    );
  }
}

class ServiceSelection {
  final Product service;
  final String employee;

  ServiceSelection({
    required this.service,
    required this.employee,
  });
}

class _EmployeeSelectionDialog extends StatelessWidget {
  final Product service;
  final Function(String) onSelected;

  const _EmployeeSelectionDialog({
    required this.service,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Lista de empleados (hardcoded por ahora)
    final employees = [
      'Carlos Pérez',
      'María González',
      'Juan Rodríguez',
      'Ana Martínez',
      'Luis Sánchez',
    ];

    return AlertDialog(
      title: Text('Seleccionar Empleado\n${service.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: employees.length,
          itemBuilder: (context, index) {
            final employee = employees[index];
            return ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(employee),
              onTap: () {
                Navigator.pop(context);
                onSelected(employee);
              },
            );
          },
        ),
      ),
    );
  }
}
