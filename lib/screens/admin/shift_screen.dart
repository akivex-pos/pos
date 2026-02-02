import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../api_service.dart';
import '../../models/shift.dart';
import '../../models/shift_total.dart';
import '../../services/auth_service.dart';
import '../../utils/cop_formatter.dart';

class ShiftScreen extends StatefulWidget {
  const ShiftScreen({super.key});

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final _api = ApiService();

  Shift? _currentShift;
  bool _loading = true;
  bool _submitting = false;

  final _initialCashController = TextEditingController();
  final _notesController = TextEditingController();

  final Map<String, TextEditingController> _reportedControllers = {};

  @override
  void initState() {
    super.initState();
    _loadCurrentShift();
  }

  @override
  void dispose() {
    _initialCashController.dispose();
    _notesController.dispose();
    for (final c in _reportedControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCurrentShift() async {
    setState(() => _loading = true);
    try {
      final shift = await _api.getCurrentShift();
      setState(() {
        _currentShift = shift;
        _buildReportedControllers(shift);
      });
    } catch (e) {
      _showSnack('Error al cargar turno actual: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _buildReportedControllers(Shift? shift) {
    for (final c in _reportedControllers.values) {
      c.dispose();
    }
    _reportedControllers.clear();

    if (shift == null) return;

    for (final t in shift.totals) {
      _reportedControllers[t.paymentMethod] = TextEditingController(
        text: t.reportedAmount.toStringAsFixed(0),
      );
    }
  }

  bool get _hasOpenShift => _currentShift?.isOpen == true;

  Future<void> _openShiftDialog() async {
    _initialCashController.text = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abrir Turno'),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: _initialCashController,
            keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monto inicial en caja',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ABRIR'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final initialCash =
        double.tryParse(_initialCashController.text.replaceAll(',', '.')) ??
            0;

    setState(() => _submitting = true);
    try {
      final shift = await _api.openShift(initialCash: initialCash);
      setState(() {
        _currentShift = shift;
        _buildReportedControllers(shift);
      });
      _showSnack('Turno abierto correctamente');
    } catch (e) {
      _showSnack('Error al abrir turno: $e', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _closeShift() async {
    final shift = _currentShift;
    if (shift == null) return;

    final Map<String, double> reportedTotals = {};
    _reportedControllers.forEach((method, controller) {
      final value =
          double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;
      reportedTotals[method] = value;
    });

    setState(() => _submitting = true);
    try {
      final closed = await _api.closeShift(
        shiftId: shift.id,
        reportedTotals: reportedTotals,
        notes: _notesController.text,
      );
      setState(() => _currentShift = closed);
      await _showCloseSummaryDialog(closed);
    } catch (e) {
      _showSnack('Error al cerrar turno: $e', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showCloseSummaryDialog(Shift shift) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cierre de Turno'),
        content: SizedBox(
          width: 420,
          child: _buildTotalsTable(shift),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: exportToCsv / imprimir
            },
            child: const Text('Imprimir Cierre'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CERRAR'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? scheme.error : scheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sesión inválida')),
      );
    }

    final isCashier = user.role.name == 'CASHIER';
    if (!(user.isAdmin || isCashier)) {
      Future.microtask(() => Navigator.of(context).pop());
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Turno y Cierre de Caja'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final shift = _currentShift;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildHeaderCard(shift),
          const SizedBox(height: 16),
          if (_hasOpenShift)
            Expanded(child: _buildOpenShiftContent(shift!))
          else
            const Expanded(
              child: Center(
                child: Text(
                  'No hay turno abierto.\nPulsa "Abrir Turno" para iniciar.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(Shift? shift) {
    final scheme = Theme.of(context).colorScheme;

    String title;
    String subtitle;

    if (shift == null || !shift.isOpen) {
      title = 'Sin turno activo';
      subtitle = 'Pulsa "Abrir Turno" para iniciar jornada de caja';
    } else {
      final d = shift.openDuration;
      final hours = d.inHours;
      final minutes = d.inMinutes.remainder(60);
      title = 'Turno abierto';
      subtitle =
      'Abierto hace ${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')} h';
    }

    return Card(
      color: scheme.primaryContainer,
      child: ListTile(
        leading: Icon(
          _hasOpenShift ? Icons.lock_clock : Icons.lock_open,
          color: scheme.primary,
          size: 32,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.onPrimaryContainer,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: scheme.onPrimaryContainer.withOpacity(0.8)),
        ),
        trailing: _submitting
            ? const SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : ElevatedButton(
          onPressed: _hasOpenShift ? _closeShift : _openShiftDialog,
          child: Text(_hasOpenShift ? 'Cerrar Turno' : 'Abrir Turno'),
        ),
      ),
    );
  }

  Widget _buildOpenShiftContent(Shift shift) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: FutureBuilder<Map<String, double>>(
            future: _api.getShiftSummary(shift.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error al cargar resumen: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              final summary = snapshot.data ?? {};
              return _buildSummaryBars(summary);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: _buildCountAndDiffTable(),
        ),
      ],
    );
  }

  Widget _buildSummaryBars(Map<String, double> summary) {
    final total = summary.values.fold<double>(0, (a, b) => a + b);
    double _ratio(double v) => total <= 0 ? 0 : (v / total).clamp(0, 1);

    Color _colorFor(String method) {
      switch (method) {
        case 'CASH':
          return Colors.green;
        case 'CARD':
          return Colors.blue;
        default:
          return Colors.purple;
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Totales esperados por método',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (summary.isEmpty)
              const Text('Sin ventas registradas aún.')
            else
              ...summary.entries.map(
                    (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(_labelForMethod(e.key)),
                      ),
                      Expanded(
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: _colorFor(e.key).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _ratio(e.value),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _colorFor(e.key),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(CopFormatter.format(e.value)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _labelForMethod(String method) {
    switch (method) {
      case 'CASH':
        return 'Efectivo';
      case 'CARD':
        return 'Tarjeta';
      case 'NEQUI':
        return 'Nequi';
      default:
        return method;
    }
  }

  Widget _buildCountAndDiffTable() {
    final methods = _reportedControllers.keys.toList()..sort();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Conteo físico y diferencias',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(2),
                    3: FlexColumnWidth(2),
                  },
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: Colors.grey,
                      width: 0.3,
                    ),
                  ),
                  children: [
                    const TableRow(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(
                            'Método',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(
                            'Esperado',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(
                            'Contado',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(6),
                          child: Text(
                            'Diferencia',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    for (final method in methods)
                      _buildCountRow(method: method),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notas de cierre (opcional)',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TableRow _buildCountRow({required String method}) {
    final controller =
        _reportedControllers[method] ?? TextEditingController(text: '0');
    final expected = 0.0; // pendiente de cruzar con summary si quieres
    final counted =
        double.tryParse(controller.text.replaceAll(',', '.')) ?? 0;
    final diff = expected - counted;
    final hasDiff = diff.abs() > 0.009;

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(_labelForMethod(method)),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(CopFormatter.format(expected)),
        ),
        Padding(
          padding: const EdgeInsets.all(4),
          child: TextField(
            controller: controller,
            keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding:
              EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            CopFormatter.format(diff),
            style: TextStyle(
              color: hasDiff ? Colors.red : Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalsTable(Shift shift) {
    final totals = shift.totals;

    if (totals.isEmpty) {
      return const Text('No hay datos de totales para este turno.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Totales finales por método de pago',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
          },
          border: TableBorder(
            horizontalInside: BorderSide(
              color: Colors.grey,
              width: 0.3,
            ),
          ),
          children: [
            const TableRow(
              children: [
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text(
                    'Método',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text(
                    'Esperado',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text(
                    'Reportado',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Text(
                    'Diferencia',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            for (final t in totals) _buildTotalRow(t),
          ],
        ),
      ],
    );
  }

  TableRow _buildTotalRow(ShiftTotal t) {
    final hasDiff = t.difference.abs() > 0.009;
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(_labelForMethod(t.paymentMethod)),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(CopFormatter.format(t.expectedAmount)),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(CopFormatter.format(t.reportedAmount)),
        ),
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            CopFormatter.format(t.difference),
            style: TextStyle(
              color: hasDiff ? Colors.red : Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> exportToCsv() async {
    // TODO
  }
}
