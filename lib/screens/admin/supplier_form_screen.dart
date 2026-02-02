import 'package:flutter/material.dart';
import '../../api_service.dart';
import '../../models/supplier.dart';

class SupplierFormScreen extends StatefulWidget {
  final Supplier? supplier;

  const SupplierFormScreen({super.key, this.supplier});

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _whatsappController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.supplier?.name ?? '');
    _emailController = TextEditingController(text: widget.supplier?.email ?? '');
    _whatsappController = TextEditingController(text: widget.supplier?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'name': _nameController.text,
      'email': _emailController.text,
      'whatsapp': _whatsappController.text,
    };

    try {
      if (widget.supplier == null) {
        await _apiService.createSupplier(data);
      } else {
        // Lógica de actualización (si se implementa en el futuro)
        // await _apiService.updateSupplier(widget.supplier!.id, data);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true); // Devuelve true para indicar éxito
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
      appBar: AppBar(title: Text(widget.supplier == null ? 'Nuevo Proveedor' : 'Editar Proveedor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nombre del Proveedor', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              TextFormField(controller: _whatsappController, decoration: const InputDecoration(labelText: 'WhatsApp (Ej: 573001234567)', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
              const SizedBox(height: 24),
              if (_isLoading) const Center(child: CircularProgressIndicator()) else ElevatedButton(onPressed: _submit, child: const Text('GUARDAR')),
            ],
          ),
        ),
      ),
    );
  }
}
