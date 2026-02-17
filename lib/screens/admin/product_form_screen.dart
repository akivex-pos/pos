import 'package:flutter/material.dart';
import '../../api_service.dart';
import '../../models/supplier.dart';
import '../../product_model.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _categoryController;
  late TextEditingController _barcodeController;
  late TextEditingController _skuController;
  late TextEditingController _costController;

  int? _selectedSupplierId;
  late Future<List<Supplier>> _suppliersFuture;
  
  // Nuevo: Tipo de producto seleccionado
  ProductType _selectedType = ProductType.STOCKABLE;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
    _priceController = TextEditingController(text: widget.product?.price.toString() ?? '');
    _stockController = TextEditingController(text: widget.product?.stock.toString() ?? '0');
    _categoryController = TextEditingController(text: widget.product?.category ?? '');
    _barcodeController = TextEditingController(text: widget.product?.barcode ?? '');
    _skuController = TextEditingController(text: widget.product?.sku ?? '');
    _costController = TextEditingController(text: widget.product?.lastPurchasePrice.toString() ?? '0');
    
    _selectedSupplierId = widget.product?.supplier?.id;
    if (widget.product != null) {
      _selectedType = widget.product!.type;
    }
    
    _suppliersFuture = _apiService.getSuppliers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Generar SKU automático si está vacío y es físico
    if (_selectedType == ProductType.STOCKABLE && _skuController.text.isEmpty) {
      _skuController.text = 'SKU-${DateTime.now().millisecondsSinceEpoch}';
    }

    final productData = {
      'name': _nameController.text,
      'description': _descriptionController.text,
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'category': _categoryController.text.toUpperCase(),
      'supplierId': _selectedSupplierId,
      'type': _selectedType.name,
      'sku': _skuController.text,
      'barcode': _barcodeController.text,
      'lastPurchasePrice': double.tryParse(_costController.text) ?? 0.0,
    };

    // Solo enviar stock si es un producto físico
    if (_selectedType == ProductType.STOCKABLE) {
      productData['stock'] = int.tryParse(_stockController.text) ?? 0;
    } else {
      // Para servicios, el stock es irrelevante (o infinito)
      productData['stock'] = 0; 
    }

    try {
      if (widget.product == null) {
        await _apiService.createProduct(productData);
      } else {
        await _apiService.updateProduct(widget.product!.id!, productData);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'Nuevo Producto' : 'Editar Producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTypeSelector(),
              const SizedBox(height: 24),
              
              // Campos comunes
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del Producto', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Precio de Venta', prefixText: '\$ ', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _categoryController,
                      decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Campos específicos para PRODUCTO FÍSICO
              if (_selectedType == ProductType.STOCKABLE) ...[
                const Divider(),
                const Text('Inventario y Logística', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _barcodeController,
                        decoration: const InputDecoration(
                          labelText: 'Código de Barras',
                          prefixIcon: Icon(Icons.qr_code),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _skuController,
                        decoration: const InputDecoration(
                          labelText: 'SKU (Opcional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock Inicial', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Costo Unitario', prefixText: '\$ ', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSupplierDropdown(),
              ],

              // Campos específicos para SERVICIO
              if (_selectedType == ProductType.SERVICE) ...[
                const Divider(),
                const Text('Detalles del Servicio', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: Colors.blue),
                  title: Text('Los servicios no manejan inventario.'),
                  subtitle: Text('Se pueden vender ilimitadamente.'),
                ),
              ],

              const SizedBox(height: 32),
              if (_isLoading) 
                const Center(child: CircularProgressIndicator()) 
              else 
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('GUARDAR PRODUCTO'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return SegmentedButton<ProductType>(
      segments: const [
        ButtonSegment(
          value: ProductType.STOCKABLE,
          label: Text('Físico'),
          icon: Icon(Icons.inventory_2),
        ),
        ButtonSegment(
          value: ProductType.SERVICE,
          label: Text('Servicio'),
          icon: Icon(Icons.spa),
        ),
        ButtonSegment(
          value: ProductType.COMPOSED,
          label: Text('Receta'),
          icon: Icon(Icons.restaurant_menu),
          enabled: false, // Deshabilitado por ahora hasta implementar recetas
        ),
      ],
      selected: {_selectedType},
      onSelectionChanged: (Set<ProductType> newSelection) {
        setState(() {
          _selectedType = newSelection.first;
        });
      },
    );
  }

  Widget _buildSupplierDropdown() {
    return FutureBuilder<List<Supplier>>(
      future: _suppliersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final suppliers = snapshot.data!;
        return DropdownButtonFormField<int>(
          value: _selectedSupplierId,
          hint: const Text('Seleccionar Proveedor'),
          items: suppliers.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
          onChanged: (value) => setState(() => _selectedSupplierId = value),
          decoration: const InputDecoration(labelText: 'Proveedor', border: OutlineInputBorder()),
        );
      },
    );
  }
}
