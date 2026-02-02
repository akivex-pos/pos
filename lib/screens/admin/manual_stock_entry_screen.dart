import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../api_service.dart';
import 'package:sistema_pos/product_model.dart'; // CORRECCIÓN DEFINITIVA: Importación de paquete

class ManualStockEntryScreen extends StatefulWidget {
  const ManualStockEntryScreen({super.key});

  @override
  State<ManualStockEntryScreen> createState() => _ManualStockEntryScreenState();
}

class _ManualStockEntryScreenState extends State<ManualStockEntryScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _typeAheadController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _costController = TextEditingController();
  Product? _selectedProduct;
  bool _isLoading = false;

  @override
  void dispose() {
    _typeAheadController.dispose();
    _quantityController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _onProductSelected(Product product) {
    setState(() {
      _selectedProduct = product;
      _typeAheadController.text = product.name;
      _costController.text = product.lastPurchasePrice > 0 
          ? product.lastPurchasePrice.toStringAsFixed(2) 
          : '';
    });
  }

  Future<void> _submitStockEntry() async {
    if (_selectedProduct == null) {
      _showError('Por favor, seleccione un producto.');
      return;
    }
    if (_quantityController.text.isEmpty || _costController.text.isEmpty) {
      _showError('Por favor, complete la cantidad y el costo.');
      return;
    }

    final quantity = int.tryParse(_quantityController.text);
    final unitCost = double.tryParse(_costController.text);

    if (quantity == null || quantity <= 0) {
      _showError('La cantidad debe ser un número positivo.');
      return;
    }
    if (unitCost == null || unitCost < 0) {
      _showError('El costo no puede ser negativo.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _apiService.confirmStockReception(_selectedProduct!.id!, quantity, unitCost);
      _showSuccess('Stock de ${_selectedProduct!.name} actualizado correctamente.');
      _resetForm();
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _resetForm() {
    _typeAheadController.clear();
    _quantityController.clear();
    _costController.clear();
    setState(() {
      _selectedProduct = null;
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
      appBar: AppBar(title: const Text('Entrada Manual de Stock')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TypeAheadField<Product>(
              controller: _typeAheadController,
              suggestionsCallback: (pattern) async {
                if (pattern.isEmpty) {
                  return [];
                }
                return await _apiService.searchProducts(pattern);
              },
              itemBuilder: (context, product) {
                return ListTile(
                  title: Text(product.name),
                  subtitle: Text('Stock Actual: ${product.stock}'),
                );
              },
              onSelected: _onProductSelected,
              builder: (context, controller, focusNode) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Buscar Producto',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            if (_selectedProduct != null) ...[
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Producto: ${_selectedProduct!.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Stock Actual: ${_selectedProduct!.stock}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Cantidad a Añadir', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Costo Unitario', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 24),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else
                        ElevatedButton.icon(
                          onPressed: _submitStockEntry,
                          icon: const Icon(Icons.check),
                          label: const Text('Confirmar Ingreso'),
                          style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                        ),
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
