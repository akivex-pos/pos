import 'package:flutter/material.dart';

import '../../api_service.dart';
import '../../main.dart'; // kError, kTextPrimary, kTextSecondary, kBgNeutral
import '../../table_model.dart';

class TableManagementScreen extends StatefulWidget {
  const TableManagementScreen({super.key});

  @override
  State<TableManagementScreen> createState() => _TableManagementScreenState();
}

class _TableManagementScreenState extends State<TableManagementScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  List<RestaurantTable> _tables = [];

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    setState(() => _isLoading = true);
    try {
      final tables = await _apiService.getTables();
      setState(() => _tables = tables);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar mesas: $e'),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showCreateOrEditTableDialog({RestaurantTable? table}) async {
    final numberController = TextEditingController(
      text: table != null ? table.number.toString() : '',
    );
    final nameController = TextEditingController(
      text: table?.name ?? '',
    );
    final capacityController = TextEditingController(
      text: (table?.capacity ?? 4).toString(),
    );

    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(table == null ? 'Agregar nueva mesa' : 'Editar mesa'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: numberController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Número',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'El número es obligatorio';
                    }
                    if (int.tryParse(v.trim()) == null) {
                      return 'Debe ser un número válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: capacityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Capacidad',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'La capacidad es obligatoria';
                    }
                    if (int.tryParse(v.trim()) == null) {
                      return 'Debe ser un número válido';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(context, true);
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final number = int.parse(numberController.text.trim());
    final capacity = int.parse(capacityController.text.trim());
    final name = nameController.text.trim();

    try {
      // Por ahora solo hay createTable en backend. Si en el futuro hay update,
      // aquí se puede ramificar para actualizar en lugar de crear.
      await _apiService.createTable(
        number,
        name: name.isEmpty ? null : name,
        capacity: capacity,
      );

      if (!mounted) return;
      await _loadTables();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            table == null
                ? 'Mesa creada correctamente'
                : 'Mesa actualizada correctamente',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar mesa: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  Future<void> _confirmDelete(RestaurantTable table) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar mesa?'),
        content: Text(
          '¿Seguro que deseas eliminar la mesa '
              '${table.number} (${table.name?.isNotEmpty == true ? table.name : 'sin nombre'})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NO'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kError,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SÍ, ELIMINAR'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _apiService.deleteTable(table.id);
      if (!mounted) return;
      await _loadTables();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mesa eliminada correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar mesa: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Mesas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadTables,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _isLoading ? null : () => _showCreateOrEditTableDialog(),
          ),
        ],
      ),
      floatingActionButton: !isWide
          ? FloatingActionButton(
        onPressed: () => _showCreateOrEditTableDialog(),
        child: const Icon(Icons.add),
      )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tables.isEmpty
          ? const Center(
        child: Text(
          'No hay mesas configuradas.',
          style: TextStyle(color: kTextSecondary),
        ),
      )
          : LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 900) {
            // Vista tipo tabla en escritorio
            return _buildDesktopTable();
          }
          // Lista en móvil/tablet
          return _buildMobileList();
        },
      ),
    );
  }

  Widget _buildDesktopTable() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Número')),
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Capacidad')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: _tables.map((table) {
              return DataRow(
                cells: [
                  DataCell(Text(table.number.toString())),
                  DataCell(Text(table.name ?? '-')),
                  DataCell(Text((table.capacity ?? 0).toString())),
                  DataCell(Text(table.status)),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar',
                          onPressed: () =>
                              _showCreateOrEditTableDialog(table: table),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: kError,
                          tooltip: 'Eliminar',
                          onPressed: () => _confirmDelete(table),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList() {
    return ListView.builder(
      itemCount: _tables.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final table = _tables[index];

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 4,
          ),
          child: ListTile(
            onTap: () => _showCreateOrEditTableDialog(table: table),
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.shade100,
              child: Text(
                table.number.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),
            title: Text(
              table.name?.isNotEmpty == true
                  ? table.name!
                  : 'Mesa ${table.number}',
            ),
            subtitle: Text(
              'Capacidad: ${table.capacity ?? 0} | Estado: ${table.status}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: kError),
              onPressed: () => _confirmDelete(table),
            ),
          ),
        );
      },
    );
  }
}
