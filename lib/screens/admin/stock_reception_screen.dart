import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import 'package:confetti/confetti.dart';
import 'dart:async';
import '../../api_service.dart';
import '../../product_model.dart';

class StockReceptionScreen extends StatefulWidget {
  const StockReceptionScreen({super.key});

  @override
  State<StockReceptionScreen> createState() => _StockReceptionScreenState();
}

class _StockReceptionScreenState extends State<StockReceptionScreen> {
  final ApiService _apiService = ApiService();
  final MobileScannerController _scannerController = MobileScannerController(facing: CameraFacing.back);
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 1));
  
  Product? _selectedProduct;
  bool _isScannerActive = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _scannerController.dispose();
    _quantityController.dispose();
    _searchController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isLoading) return;
    final barcode = capture.barcodes.first.rawValue;
    if (barcode == null) return;

    Vibration.vibrate(duration: 100);
    setState(() => _isLoading = true);
    
    try {
      // Asumimos que el backend puede buscar un producto por su código de barras
      // Esto puede requerir un nuevo método en ApiService, por ahora simulamos con getProducts
      final products = await _apiService.getProducts();
      final foundProduct = products.firstWhere((p) => p.id.toString() == barcode, orElse: () => throw Exception('Producto no encontrado'));
      
      setState(() {
        _selectedProduct = foundProduct;
        _isScannerActive = false;
      });
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmReception() async {
    if (_selectedProduct == null || _quantityController.text.isEmpty) return;
    
    final quantity = int.tryParse(_quantityController.text);
    if (quantity == null) {
      _showError('Cantidad inválida.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _apiService.adjustStock(_selectedProduct!.id!, quantity);
      _confettiController.play();
      _showSuccess('¡Stock de ${_selectedProduct!.name} actualizado!');
      _resetForm();
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    setState(() {
      _selectedProduct = null;
      _searchController.clear();
      _quantityController.clear();
      _isScannerActive = false;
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
      appBar: AppBar(title: const Text('Recepción de Mercancía')),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              _buildSearchBar(),
              if (_isScannerActive) _buildScannerView(),
              if (!_isScannerActive && _selectedProduct != null) _buildConfirmationForm(),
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
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar producto o escanear código...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) { /* Lógica de búsqueda manual */ },
            ),
          ),
          IconButton(
            icon: Icon(_isScannerActive ? Icons.close : Icons.camera_alt),
            onPressed: () => setState(() {
              _isScannerActive = !_isScannerActive;
              if (!_isScannerActive) _scannerController.stop();
            }),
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
            onDetect: _onBarcodeDetected,
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmationForm() {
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
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: _resetForm, child: const Text('Cancelar')),
                  ElevatedButton(onPressed: _confirmReception, child: const Text('Confirmar Ingreso')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
