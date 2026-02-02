import 'package:flutter/material.dart';

import '../../api_service.dart';
import '../../models/shift.dart';
import '../../utils/cop_formatter.dart';

class ShiftScreen extends StatefulWidget {
  const ShiftScreen({super.key});

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final ApiService _apiService = ApiService();
  Shift? _currentShift;
  bool _isLoading = true;
  final TextEditingController _initialCashController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentShift();
  }

  @override
  void dispose() {
    _initialCashController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentShift() async {
    setState(() => _isLoading = true);
    try {
      final shift = await _apiService.getCurrentShift();
      setState(() => _currentShift = shift);
    } catch (e) {
      _showError('Error al cargar turno: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openShift() async {
    if (_initialCashController.text.isEmpty) {
      _showError('Ingrese el monto inicial');
      return;
    }
    final amount = double.tryParse(
      _initialCashController.text.replaceAll(',', '.'),
    );
    if (amount == null || amount < 0) {
      _showError('Monto inválido');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final shift = await _apiService.openShift(initialCash: amount);
      setState(() => _currentShift = shift);
      _showSuccess('Turno abierto correctamente');
    } catch (e) {
      _showError('Error al abrir turno: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Turno')),
      body: _currentShift == null
          ? _buildOpenShiftForm()
          : _buildShiftDetails(_currentShift!),
    );
  }

  Widget _buildOpenShiftForm() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.point_of_sale, size: 80, color: Colors.orange),
            const SizedBox(height: 20),
            const Text(
              'No hay un turno activo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Ingrese el monto base de la caja para iniciar.'),
            const SizedBox(height: 30),
            TextField(
              controller: _initialCashController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Base de Caja',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _openShift,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('ABRIR TURNO'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftDetails(Shift shift) {
    final openedAt = shift.openedAt;
    final openedAtStr = openedAt.toLocal().toString().substring(0, 19);

    // Si quieres mostrar algo aproximado de ventas, podrías usar shift.totals
    // pero como el modelo no tiene totalSalesX, aquí solo mostramos base inicial.
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Colors.green.shade50,
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Turno Activo'),
              subtitle: Text('Iniciado: $openedAtStr'),
            ),
          ),
          const SizedBox(height: 20),
          _DetailRow(label: 'Base Inicial:', value: shift.initialCash),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: () {
              // Aquí navegaremos a la pantalla de cierre (CloseShiftScreen)
              // Navigator.push(...)
            },
            icon: const Icon(Icons.lock_clock),
            label: const Text('REALIZAR CIERRE DE CAJA'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final double value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            CopFormatter.format(value),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
