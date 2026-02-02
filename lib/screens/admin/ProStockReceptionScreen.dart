import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../api_service.dart';
import '../../models/supplier.dart';
import '../../services/auth_service.dart';
import '../../main.dart'; // kError, kTextPrimary, kTextSecondary

class ProStockReceptionScreen extends StatefulWidget {
  const ProStockReceptionScreen({super.key});

  @override
  State<ProStockReceptionScreen> createState() =>
      _ProStockReceptionScreenState();
}

class _ProStockReceptionScreenState extends State<ProStockReceptionScreen> {
  final ApiService _api = ApiService();

  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _manualNameController = TextEditingController();
  final TextEditingController _manualCodeController = TextEditingController();
  final TextEditingController _manualQtyController =
  TextEditingController(text: '1');
  final TextEditingController _manualCostController =
  TextEditingController(text: '0');
  final TextEditingController _manualObsController = TextEditingController();

  Supplier? _selectedSupplier;
  List<Supplier> _suppliers = [];

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  int? _scannedProductId;
  String? _scannedProductName;
  double? _scannedUnitCost;

  final TextEditingController _scanQtyController =
  TextEditingController(text: '1');
  final TextEditingController _scanCostController =
  TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _manualNameController.dispose();
    _manualCodeController.dispose();
    _manualQtyController.dispose();
    _manualCostController.dispose();
    _manualObsController.dispose();
    _scanQtyController.dispose();
    _scanCostController.dispose();
    super.dispose();
  }

  Future<void> _loadSuppliers() async {
    try {
      final suppliers = await _api.getSuppliers();
      if (!mounted) return;
      setState(() {
        _suppliers = suppliers;
      });
    } catch (_) {
      // si falla, simplemente no mostramos proveedores
    }
  }

  void _setLoading(bool value) {
    if (!mounted) return;
    setState(() => _isLoading = value);
  }

  void _setError(String? message) {
    if (!mounted) return;
    setState(() => _errorMessage = message);
  }

  void _setSuccess(String? message) {
    if (!mounted) return;
    setState(() => _successMessage = message);
  }

  Future<void> _searchOrScanByCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _setError('Ingresa o escanea un código de barras.');
      return;
    }

    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final item = await _api.getPurchaseOrderDetailsByBarcode(code);
      if (!mounted) return;

      setState(() {
        _scannedProductId = item.productId;
        _scannedProductName = item.productName;
        _scannedUnitCost = item.unitPrice;
        _scanCostController.text = item.unitPrice.toStringAsFixed(2);
        _scanQtyController.text = item.expectedQuantity.toString();
      });

      _setSuccess('Producto encontrado: ${item.productName}');
    } catch (e) {
      _setError(e.toString());
      setState(() {
        _scannedProductId = null;
        _scannedProductName = null;
        _scannedUnitCost = null;
      });
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _registerScannedEntry() async {
    if (_scannedProductId == null) {
      _setError('No hay producto escaneado para registrar.');
      return;
    }

    final qty = int.tryParse(_scanQtyController.text.trim());
    final cost =
    double.tryParse(_scanCostController.text.trim().replaceAll(',', '.'));

    if (qty == null || qty <= 0) {
      _setError('Cantidad inválida.');
      return;
    }
    if (cost == null || cost < 0) {
      _setError('Costo unitario inválido.');
      return;
    }

    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      await _api.registerStockEntry(
        productId: _scannedProductId!,
        quantity: qty,
        unitCost: cost,
        supplierId: _selectedSupplier?.id,
        observations: 'Ingreso por escáner',
      );
      _setSuccess('Ingreso registrado correctamente.');
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _openManualDialog() async {
    _manualNameController.clear();
    _manualCodeController.clear();
    _manualQtyController.text = '1';
    _manualCostController.text = '0';
    _manualObsController.clear();

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Agregar manualmente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _manualNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _manualCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Código interno / barras (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _manualQtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _manualCostController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Costo unitario',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _manualObsController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones (opcional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = _manualNameController.text.trim();
                final qty = int.tryParse(_manualQtyController.text.trim());
                final cost = double.tryParse(
                  _manualCostController.text.trim().replaceAll(',', '.'),
                );

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                      Text('El nombre del producto es obligatorio.'),
                      backgroundColor: kError,
                    ),
                  );
                  return;
                }
                if (qty == null || qty <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cantidad inválida.'),
                      backgroundColor: kError,
                    ),
                  );
                  return;
                }
                if (cost == null || cost < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Costo unitario inválido.'),
                      backgroundColor: kError,
                    ),
                  );
                  return;
                }

                Navigator.pop(ctx);

                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                  _successMessage = null;
                });

                try {
                  await _api.registerStockEntry(
                    productId: 0, // ajusta cuando el backend acepte name/código
                    quantity: qty,
                    unitCost: cost,
                    supplierId: _selectedSupplier?.id,
                    observations: _manualObsController.text.trim().isEmpty
                        ? 'Ingreso manual: $name'
                        : _manualObsController.text.trim(),
                  );
                  _setSuccess('Ingreso manual registrado correctamente.');
                } catch (e) {
                  _setError(e.toString());
                } finally {
                  _setLoading(false);
                }
              },
              child: const Text('GUARDAR'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScannerSection() {
    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recepción por código / escáner',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    decoration: const InputDecoration(
                      labelText: 'Código de barras o interno',
                      prefixIcon: Icon(Icons.qr_code_2),
                    ),
                    onSubmitted: (_) => _searchOrScanByCode(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _searchOrScanByCode,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar'),
                ),
                if (isMobile) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _openMobileScanner,
                    icon: const Icon(Icons.camera_alt_outlined),
                    tooltip: 'Escanear con cámara',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (_scannedProductId != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _scannedProductName ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _scanQtyController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Cantidad a ingresar',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _scanCostController,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Costo unitario',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _registerScannedEntry,
                      icon: const Icon(Icons.download_done_rounded),
                      label: const Text('Registrar ingreso'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMobileScanner() async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Escanear código'),
          content: SizedBox(
            width: 320,
            height: 320,
            child: MobileScanner(
              onDetect: (capture) {
                final barcodes = capture.barcodes;
                if (barcodes.isNotEmpty) {
                  final value = barcodes.first.rawValue;
                  if (value != null && value.isNotEmpty) {
                    Navigator.of(ctx).pop();
                    _codeController.text = value;
                    _searchOrScanByCode();
                  }
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CERRAR'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSupplierDropdown() {
    if (_suppliers.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonFormField<Supplier>(
        value: _selectedSupplier,
        items: _suppliers
            .map(
              (s) => DropdownMenuItem<Supplier>(
            value: s,
            child: Text(s.name),
          ),
        )
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedSupplier = value;
          });
        },
        decoration: const InputDecoration(
          labelText: 'Proveedor (opcional)',
        ),
      ),
    );
  }

  Widget _buildStatusMessages() {
    if (_errorMessage == null && _successMessage == null) {
      return const SizedBox.shrink();
    }
    final bool isError = _errorMessage != null;
    final String message = _errorMessage ?? _successMessage ?? '';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
          isError ? kError.withOpacity(0.06) : Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isError ? kError : Colors.green,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: isError ? kError : Colors.green,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: isError ? kError : kTextPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        onPressed: _openManualDialog,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Agregar manualmente'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final canAccess = auth.currentUser?.isAdmin ?? false;
    if (!canAccess) {
      return const Scaffold(
        body: Center(
          child: Text('No tienes permisos para acceder a esta pantalla.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recepción de Mercancía'),
      ),
      body: Stack(
        children: [
          ListView(
            children: [
              _buildScannerSection(),
              const SizedBox(height: 8),
              _buildSupplierDropdown(),
              const SizedBox(height: 8),
              _buildManualButton(),
              const SizedBox(height: 8),
              _buildStatusMessages(),
              const SizedBox(height: 24),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.12),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
