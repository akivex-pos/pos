import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import '../../api_service.dart';
import '../../models/scanned_item.dart';

class StockReceptionScannerScreen extends StatefulWidget {
  const StockReceptionScannerScreen({super.key});

  @override
  State<StockReceptionScannerScreen> createState() => _StockReceptionScannerScreenState();
}

class _StockReceptionScannerScreenState extends State<StockReceptionScannerScreen> {
  final ApiService _apiService = ApiService();
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final barcode = capture.barcodes.first.rawValue;
    if (barcode == null) {
      _showError('No se pudo leer el código.');
      setState(() => _isProcessing = false);
      return;
    }

    Vibration.vibrate(duration: 100);
    _scannerController.stop();

    try {
      final item = await _apiService.getPurchaseOrderDetailsByBarcode(barcode);
      _showConfirmationDialog(item);
    } catch (e) {
      _showError(e.toString());
      _scannerController.start();
      setState(() => _isProcessing = false);
    }
  }

  void _showConfirmationDialog(ScannedPurchaseOrderItem item) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Recepción'),
        content: Text('¿Recibiste ${item.expectedQuantity} unidades de ${item.productName} del proveedor ${item.supplierName}?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _scannerController.start();
              setState(() => _isProcessing = false);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _confirmReception(item);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReception(ScannedPurchaseOrderItem item) async {
    try {
      // El método confirmStockReception necesita: productId, quantity, unitCost
      await _apiService.confirmStockReception(
        item.productId,
        item.expectedQuantity,
        item.unitPrice,
      );

      _showSuccess('Stock actualizado correctamente.');
    } catch (e) {
      _showError(e.toString());
    } finally {
      _scannerController.start();
      setState(() => _isProcessing = false);
    }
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
      appBar: AppBar(title: const Text('Recepción de Stock')),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onBarcodeDetected,
          ),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green, width: 4),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}