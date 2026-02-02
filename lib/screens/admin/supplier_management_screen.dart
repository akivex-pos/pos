import 'package:flutter/material.dart';

import '../../api_service.dart';
import '../../models/supplier.dart';
import '../../main.dart'; // para kError, kTextPrimary

class SupplierManagementScreen extends StatefulWidget {
  const SupplierManagementScreen({super.key});

  @override
  State<SupplierManagementScreen> createState() =>
      _SupplierManagementScreenState();
}

class _SupplierManagementScreenState extends State<SupplierManagementScreen> {
  final ApiService _api = ApiService();
  late Future<List<Supplier>> _futureSuppliers;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _futureSuppliers = _api.getSuppliers();
  }

  void _reload() {
    setState(() {
      _futureSuppliers = _api.getSuppliers();
    });
  }

  void _showSnack(String msg, {bool error = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? kError : theme.colorScheme.primary,
      ),
    );
  }

  Future<void> _openSupplierForm({Supplier? supplier}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => _SupplierFormDialog(supplier: supplier),
    );

    if (result == true) {
      _reload();
    }
  }

  Future<void> _confirmDelete(Supplier supplier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar proveedor'),
        content: Text(
          '¿Estás seguro de que quieres eliminar al proveedor "${supplier.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      await _api.deleteSupplier(supplier.id);
      _showSnack('Proveedor eliminado correctamente.');
      _reload();
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Proveedores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openSupplierForm(),
          ),
        ],
      ),
      floatingActionButton: isWide
          ? null
          : FloatingActionButton(
        onPressed: () => _openSupplierForm(),
        tooltip: 'Nuevo proveedor',
        child: const Icon(Icons.add),
      ),
      body: Stack(
        children: [
          FutureBuilder<List<Supplier>>(
            future: _futureSuppliers,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final suppliers = snapshot.data ?? [];
              if (suppliers.isEmpty) {
                return const Center(
                  child: Text('No hay proveedores registrados.'),
                );
              }

              // En escritorio mostramos tipo grid/tabla ligera, en móvil lista
              if (isWide) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: suppliers.length,
                      separatorBuilder: (_, __) =>
                      const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final s = suppliers[index];
                        return ListTile(
                          title: Text(
                            s.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (s.contactName != null &&
                                  s.contactName!.isNotEmpty)
                                'Contacto: ${s.contactName}',
                              if (s.phone != null && s.phone!.isNotEmpty)
                                'Tel: ${s.phone}',
                              if (s.email != null && s.email!.isNotEmpty)
                                s.email!,
                            ].join(' · '),
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: 'Editar',
                                onPressed: () =>
                                    _openSupplierForm(supplier: s),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: kError,
                                tooltip: 'Eliminar',
                                onPressed: () => _confirmDelete(s),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              }

              // Móvil: lista simple con scroll
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: suppliers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final s = suppliers[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        s.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (s.contactName != null &&
                              s.contactName!.isNotEmpty)
                            Text('Contacto: ${s.contactName}'),
                          if (s.phone != null && s.phone!.isNotEmpty)
                            Text('Tel: ${s.phone}'),
                          if (s.email != null && s.email!.isNotEmpty)
                            Text(s.email!),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _openSupplierForm(supplier: s);
                          } else if (value == 'delete') {
                            _confirmDelete(s);
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Editar'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Eliminar'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (_isBusy)
            Container(
              color: Colors.black.withOpacity(0.08),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}

class _SupplierFormDialog extends StatefulWidget {
  const _SupplierFormDialog({this.supplier});

  final Supplier? supplier;

  @override
  State<_SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<_SupplierFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  late TextEditingController _nameCtrl;
  late TextEditingController _contactCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _notesCtrl;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.supplier?.name ?? '');
    _contactCtrl =
        TextEditingController(text: widget.supplier?.contactName ?? '');
    _phoneCtrl = TextEditingController(text: widget.supplier?.phone ?? '');
    _emailCtrl = TextEditingController(text: widget.supplier?.email ?? '');
    _notesCtrl = TextEditingController(text: widget.supplier?.notes ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final data = {
      'name': _nameCtrl.text.trim(),
      'contactName': _contactCtrl.text.trim().isEmpty
          ? null
          : _contactCtrl.text.trim(),
      'phone':
      _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      'email':
      _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      'notes':
      _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    };

    try {
      if (widget.supplier == null) {
        await _api.createSupplier(data);
      } else {
        await _api.updateSupplier(widget.supplier!.id, data);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    final title =
    widget.supplier == null ? 'Nuevo proveedor' : 'Editar proveedor';

    final form = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nombre *',
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'El nombre es obligatorio';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _contactCtrl,
            decoration: const InputDecoration(
              labelText: 'Persona de contacto',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneCtrl,
            decoration: const InputDecoration(
              labelText: 'Teléfono',
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailCtrl,
            decoration: const InputDecoration(
              labelText: 'Email',
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              labelText: 'Notas',
            ),
            maxLines: 2,
          ),
        ],
      ),
    );

    final actions = [
      TextButton(
        onPressed: _isSaving ? null : () => Navigator.pop(context, false),
        child: const Text('CANCELAR'),
      ),
      ElevatedButton(
        onPressed: _isSaving ? null : _save,
        child: Text(_isSaving ? 'GUARDANDO...' : 'GUARDAR'),
      ),
    ];

    if (isWide) {
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: form),
        actions: actions,
      );
    }

    // En móvil, usar BottomSheet tipo full-screen
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                    _isSaving ? null : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(child: SingleChildScrollView(child: form)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
