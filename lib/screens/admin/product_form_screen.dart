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

  int? _selectedSupplierId;
  late Future<List<Supplier>> _suppliersFuture;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
    _priceController = TextEditingController(text: widget.product?.price.toString() ?? '');
    _stockController = TextEditingController(text: widget.product?.stock.toString() ?? '');
    _categoryController = TextEditingController(text: widget.product?.category ?? '');
    _selectedSupplierId = widget.product?.supplier?.id;
    _suppliersFuture = _apiService.getSuppliers();
  }

  // ... (dispose controllers)

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final productData = {
      'name': _nameController.text,
      'description': _descriptionController.text,
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'stock': int.tryParse(_stockController.text) ?? 0,
      'category': _categoryController.text.toUpperCase(),
      'supplierId': _selectedSupplierId,
    };

    try {
      if (widget.product == null) {
        await _apiService.createProduct(productData);
      } else {
        await _apiService.updateProduct(widget.product!.id!, productData);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      // ... (error handling)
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
              // ... (otros text form fields)
              _buildSupplierDropdown(),
              const SizedBox(height: 24),
              if (_isLoading) const Center(child: CircularProgressIndicator()) else ElevatedButton(onPressed: _submit, child: const Text('GUARDAR')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupplierDropdown() {
    return FutureBuilder<List<Supplier>>(
      future: _suppliersFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final suppliers = snapshot.data!;
        return DropdownButtonFormField<int>(
          value: _selectedSupplierId,
          hint: const Text('Seleccionar Proveedor'),
          items: suppliers.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
          onChanged: (value) => setState(() => _selectedSupplierId = value),
          decoration: const InputDecoration(labelText: 'Proveedor'),
        );
      },
    );
  }
}
