import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:confetti/confetti.dart';
import 'package:vibration/vibration.dart';
import '../../api_service.dart';
import '../../product_model.dart';
import '../../models/reception_history_item.dart';
import 'package:intl/intl.dart';

class ProStockReceptionScreen extends StatefulWidget {
  const ProStockReceptionScreen({super.key});

  @override
  State<ProStockReceptionScreen> createState() => _ProStockReceptionScreenState();
}

class _ProStockReceptionScreenState extends State<ProStockReceptionScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _typeAheadController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 1));
  // CORRECCIÓN: El controlador se inicializa sin auto-iniciar
  final MobileScannerController _scannerController = MobileScannerController(autoStart: false);
  
  Product? _selectedProduct;
  List<ReceptionHistoryItem> _history = [];
  bool _isScannerActive = false;
  bool _isLoading = false;
  double _totalEntryCost = 0.0;

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(_calculateTotal);
    _costController.addListener(_calculateTotal);
    _fetchHistory();
  }

  @override
  void dispose() {
    _typeAheadController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    _confettiController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final cost = double.tryParse(_costController.text) ?? 0.0;
    setState(() => _totalEntryCost = quantity * cost);
  }

  Future<void> _fetchHistory() async {
    // final history = await _apiService.getRecentReceptions();
    // setState(() => _history = history);
  }

  void _onProductSelected(Product product) {
    setState(() {
      _selectedProduct = product;
      _typeAheadController.text = product.name;
      _costController.text = product.lastPurchasePrice.toStringAsFixed(2);
      if (_isScannerActive) {
        _scannerController.stop();
        _isScannerActive = false;
      }
    });
  }

  Future<void> _confirmReception() async {
    if (_selectedProduct == null || _quantityController.text.isEmpty || _costController.text.isEmpty) {
      _showError('Por favor, complete todos los campos.');
      return;
    }
    
    final quantity = int.tryParse(_quantityController.text);
    final unitCost = double.tryParse(_costController.text);

    if (quantity == null || quantity <= 0) {
      _showError('Cantidad inválida.');
      return;
    }
    if (unitCost == null || unitCost < 0) { // Permitir costo cero
      _showError('Costo unitario inválido.');
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isLoading = true);

    try {
      await _apiService.confirmStockReception(
        _selectedProduct!.id!,
        quantity,
        unitCost,
      );
      _confettiController.play();
      _showSuccess('¡Stock de ${_selectedProduct!.name} actualizado!');
      _resetForm();
      _fetchHistory();
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _typeAheadController.clear();
    _quantityController.clear();
    _costController.clear();
    setState(() {
      _selectedProduct = null;
      _isScannerActive = false;
      _totalEntryCost = 0.0;
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ingreso de Mercancía Pro')),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              _buildSearchBar(),
              if (_isScannerActive) _buildScannerView(),
              if (!_isScannerActive && _selectedProduct != null) _buildConfirmationForm(),
              if (!_isScannerActive && _selectedProduct == null && _history.isNotEmpty) _buildHistoryList(),
            ],
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TypeAheadField<Product>(
              controller: _typeAheadController,
              suggestionsCallback: (pattern) async {
                if (pattern.isEmpty) return [];
                return await _apiService.searchProducts(pattern);
              },
              itemBuilder: (context, product) {
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text('Stock: ${product.stock}'),
                );
              },
              onSelected: _onProductSelected,
              builder: (context, controller, focusNode) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    hintText: 'Buscar producto o escanear código...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                );
              },
            ),
          ),
          IconButton(
            icon: Icon(_isScannerActive ? Icons.no_photography : Icons.camera_alt),
            onPressed: () {
              setState(() {
                _isScannerActive = !_isScannerActive;
                if (_isScannerActive) {
                  _scannerController.start();
                } else {
                  _scannerController.stop();
                }
              });
            },
            tooltip: 'Escanear Código',
          ),
        ],
      ),
    );
  }

  Widget _buildScannerView() {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: MobileScanner(
            controller: _scannerController,
            onDetect: (capture) async {
              if (_isLoading) return;
              final barcode = capture.barcodes.first.rawValue;
              if (barcode == null) return;

              Vibration.vibrate(duration: 100);
              setState(() => _isLoading = true);

              try {
                final products = await _apiService.searchProducts(barcode);
                if (products.isNotEmpty) {
                  _onProductSelected(products.first);
                } else {
                  throw Exception('Producto no encontrado para el código: $barcode');
                }
              } catch (e) {
                _showError(e.toString());
              } finally {
                if(mounted) setState(() => _isLoading = false);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmationForm() {
    final currencyFormat = NumberFormat.currency(locale: 'es_CO', symbol: '\$');
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_selectedProduct!.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Stock Actual: ${_selectedProduct!.stock}', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad Recibida',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _costController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Costo Unitario de Compra',
                  hintText: 'Sugerido: ${currencyFormat.format(_selectedProduct!.lastPurchasePrice)}',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Total de esta entrada: ${currencyFormat.format(_totalEntryCost)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: _resetForm, child: const Text('Cancelar')),
                  ElevatedButton(
                    onPressed: _confirmReception,
                    child: const Text('Finalizar Ingreso'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    final currencyFormat = NumberFormat.currency(locale: 'es_CO', symbol: '\$');
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text('Últimos Ingresos:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final item = _history[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text('Cant: ${item.quantity} | Costo Unit: ${currencyFormat.format(item.unitCost)}'),
                  trailing: Text('Total: ${currencyFormat.format(item.quantity * item.unitCost)}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
