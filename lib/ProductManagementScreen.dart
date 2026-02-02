// lib/ProductManagementScreen.dart
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'api_service.dart';
import 'main.dart'; // kError, kTextPrimary, etc.
import 'product_model.dart';
import 'models/menu_category.dart';
import 'utils/currency_formatter.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final ApiService _api = ApiService();

  late Future<void> _loadFuture;
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<MenuCategory> _categories = [];

  String _search = '';
  String _selectedCategory = 'TODAS';
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadData();
  }

  Future<void> _loadData() async {
    try {
      final products = await _api.getProducts();
      final categories = await _api.getCategories();
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _categories = categories;
        _applyFilter();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar menú: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  void _applyFilter() {
    final q = _search.trim().toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        final matchesCategory = _selectedCategory == 'TODAS' ||
            p.category.toUpperCase() == _selectedCategory;
        final matchesQuery = q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _onCategoryChanged(String? value) {
    if (value == null) return;
    setState(() => _selectedCategory = value);
    _applyFilter();
  }

  void _showSnack(String msg, {bool error = false}) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? kError : scheme.primary,
      ),
    );
  }

  Future<void> _openProductForm({Product? product}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ProductFormDialog(
        product: product,
        categories: _categories,
      ),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Eliminar "${product.name}" del menú?\n'
              'Esta acción no se puede deshacer.',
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
    if (ok != true) return;

    setState(() => _isBusy = true);
    try {
      if (product.id != null) {
        await _api.deleteProduct(product.id!);
      }
      _showSnack('Producto eliminado.');
      await _loadData();
    } catch (e) {
      _showSnack('Error: $e', error: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _manageCategories() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (ctx) =>
          _CategoryManagementDialog(categories: _categories),
    );
    if (changed == true) {
      _loadFuture = _loadData();
      setState(() {});
    }
  }

  Future<void> _importFromExcel() async {
    try {
      setState(() => _isBusy = true);
      if (kIsWeb) {
        final result = await FilePicker.platform.pickFiles(
          withData: true,
          type: FileType.custom,
          allowedExtensions: ['xlsx', 'xls'],
        );
        if (result == null || result.files.single.bytes == null) {
          setState(() => _isBusy = false);
          return;
        }
        final bytes = result.files.single.bytes!;
        final fileName = result.files.single.name;
        await _api.importProductsFromExcel(bytes, fileName);
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['xlsx', 'xls'],
        );
        if (result == null || result.files.single.path == null) {
          setState(() => _isBusy = false);
          return;
        }
        final path = result.files.single.path!;
        final file = File(path);
        final bytes = await file.readAsBytes();
        final fileName = file.uri.pathSegments.last;
        await _api.importProductsFromExcel(bytes, fileName);
      }
      _showSnack('Menú importado correctamente.');
      await _loadData();
    } catch (e) {
      _showSnack('Error al importar productos: $e', error: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Menú'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            tooltip: 'Importar desde Excel',
            onPressed: _importFromExcel,
          ),
          IconButton(
            icon: const Icon(Icons.category),
            tooltip: 'Gestionar categorías',
            onPressed: _manageCategories,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nuevo producto',
            onPressed: () => _openProductForm(),
          ),
        ],
      ),
      body: Stack(
        children: [
          FutureBuilder<void>(
            future: _loadFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  _allProducts.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final categoryNames = [
                'TODAS',
                ..._categories
                    .map((c) => c.name.toUpperCase())
                    .toSet(),
              ];

              final content = Column(
                children: [
                  _FilterBar(
                    search: _search,
                    onSearchChanged: (value) {
                      setState(() {
                        _search = value;
                        _applyFilter();
                      });
                    },
                    categories: categoryNames,
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: _onCategoryChanged,
                  ),
                  Expanded(
                    child: _filteredProducts.isEmpty
                        ? const Center(
                      child: Text('No hay productos en el menú.'),
                    )
                        : isWide
                        ? _DesktopMenuTable(
                      products: _filteredProducts,
                      onEdit: _openProductForm,
                      onDelete: _confirmDeleteProduct,
                    )
                        : _MobileMenuList(
                      products: _filteredProducts,
                      onEdit: _openProductForm,
                      onDelete: _confirmDeleteProduct,
                    ),
                  ),
                ],
              );

              return RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: content,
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
      floatingActionButton: !isWide
          ? FloatingActionButton(
        onPressed: () => _openProductForm(),
        tooltip: 'Nuevo producto',
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}

// -----------------------------------------------------------------------------
// Barra de filtros (texto + categoría)
// -----------------------------------------------------------------------------

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.search,
    required this.onSearchChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  final String search;
  final ValueChanged<String> onSearchChanged;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: isWide
          ? Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar en menú',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: selectedCategory,
              items: categories
                  .map(
                    (c) => DropdownMenuItem(
                  value: c,
                  child: Text(c),
                ),
              )
                  .toList(),
              onChanged: onCategoryChanged,
              decoration: const InputDecoration(
                labelText: 'Categoría',
              ),
            ),
          ),
        ],
      )
          : Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Buscar en menú',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: onSearchChanged,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedCategory,
            items: categories
                .map(
                  (c) => DropdownMenuItem(
                value: c,
                child: Text(c),
              ),
            )
                .toList(),
            onChanged: onCategoryChanged,
            decoration: const InputDecoration(
              labelText: 'Categoría',
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Tabla de escritorio
// -----------------------------------------------------------------------------

class _DesktopMenuTable extends StatelessWidget {
  const _DesktopMenuTable({
    required this.products,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final void Function({Product? product}) onEdit;
  final void Function(Product product) onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Descripción')),
              DataColumn(label: Text('Categoría')),
              DataColumn(label: Text('Precio')),
              DataColumn(label: Text('Stock')),
              DataColumn(label: Text('Costo')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: products.map((p) {
              final isLowStock = p.stock <= p.lowStockThreshold;
              return DataRow(
                cells: [
                  DataCell(Text(p.name)),
                  DataCell(
                    SizedBox(
                      width: 220,
                      child: Text(
                        p.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(Text(p.category)),
                  DataCell(
                    Text(CopFormatter.format(p.price)),
                  ),
                  DataCell(
                    Row(
                      children: [
                        Text(
                          p.stock.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isLowStock ? kError : kTextPrimary,
                          ),
                        ),
                        if (isLowStock)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: kError,
                            ),
                          ),
                      ],
                    ),
                  ),
                  DataCell(
                    Text(CopFormatter.format(p.lastPurchasePrice)),
                  ),
                  DataCell(
                    Text(
                      p.active ? 'ACTIVO' : 'INACTIVO',
                      style: TextStyle(
                        color: p.active ? Colors.green : kError,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar',
                          onPressed: () => onEdit(product: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: kError,
                          tooltip: 'Eliminar',
                          onPressed: () => onDelete(p),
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
}

// -----------------------------------------------------------------------------
// Lista mobile (Card sin overflow)
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// Lista mobile (Card sin overflow)
// -----------------------------------------------------------------------------

class _MobileMenuList extends StatelessWidget {
  const _MobileMenuList({
    required this.products,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final void Function({Product? product}) onEdit;
  final void Function(Product product) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final p = products[index];
        final isLowStock = p.stock <= p.lowStockThreshold;

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Columna principal (ocupa todo el ancho disponible)
                Expanded(
                  child: InkWell(
                    onTap: () => onEdit(product: p),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min, // altura se adapta al contenido
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          p.category,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p.description,
                          maxLines: 3, // límite de líneas para evitar overflow
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Stock: '),
                            Text(
                              p.stock.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isLowStock ? kError : null,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Costo: ${CopFormatter.format(p.lastPurchasePrice)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          p.active ? 'ACTIVO' : 'INACTIVO',
                          style: TextStyle(
                            color: p.active ? Colors.green : kError,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Columna derecha: precio + menú contextual
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CopFormatter.format(p.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (action) {
                        if (action == 'edit') {
                          onEdit(product: p);
                        } else if (action == 'delete') {
                          onDelete(p);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Editar'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Eliminar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


// -----------------------------------------------------------------------------
// Formulario de producto (crear/editar)
// -----------------------------------------------------------------------------

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({
    this.product,
    required this.categories,
  });

  final Product? product;
  final List<MenuCategory> categories;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _lowStockCtrl;
  late TextEditingController _costCtrl;
  bool _active = true;
  MenuCategory? _selectedCategory;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(0) : '0',
    );
    _stockCtrl = TextEditingController(
      text: p != null ? p.stock.toString() : '0',
    );
    _lowStockCtrl = TextEditingController(
      text: p != null ? p.lowStockThreshold.toString() : '5',
    );
    _costCtrl = TextEditingController(
      text: p != null ? p.lastPurchasePrice.toStringAsFixed(0) : '0',
    );
    _categoryCtrl = TextEditingController();
    _active = p?.active ?? true;

    if (p != null) {
      _selectedCategory = widget.categories.firstWhere(
            (c) => c.id == p.categoryId,
        orElse: () {
          final catName = p.category.toUpperCase();
          return widget.categories.firstWhere(
                (c) => c.name.toUpperCase() == catName,
            orElse: () => MenuCategory(
              id: p.categoryId,
              name: catName,
            ),
          );
        },
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _categoryCtrl.dispose();
    _stockCtrl.dispose();
    _lowStockCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(
      _priceCtrl.text.trim().replaceAll(',', '.'),
    ) ??
        0;
    final cost = double.tryParse(
      _costCtrl.text.trim().replaceAll(',', '.'),
    ) ??
        0;
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;
    final low = int.tryParse(_lowStockCtrl.text.trim()) ?? 5;

    int categoryId = 0;
    String categoryName;

    if (_selectedCategory != null) {
      categoryId = _selectedCategory!.id;
      categoryName = _selectedCategory!.name;
    } else {
      categoryName = _categoryCtrl.text.trim().isEmpty
          ? 'GENERAL'
          : _categoryCtrl.text.trim();
    }

    if (widget.product != null && categoryId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes seleccionar una categoría válida.'),
          backgroundColor: kError,
        ),
      );
      return;
    }

    final data = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'price': price,
      'stock': stock,
      'lowStockThreshold': low,
      'active': _active,
      'lastPurchasePrice': cost,
    };

    if (categoryId != 0) {
      data['categoryId'] = categoryId;
    } else {
      data['category'] = categoryName;
    }

    setState(() => _saving = true);
    try {
      if (widget.product == null) {
        await _api.createProduct(data);
      } else {
        await _api.updateProduct(widget.product!.id!, data);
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
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _formattedPriceHelper() {
    final raw = _priceCtrl.text.trim();
    if (raw.isEmpty) return null;
    final value = double.tryParse(raw.replaceAll(',', '.'));
    if (value == null) return null;
    return CopFormatter.format(value);
  }

  String? _formattedCostHelper() {
    final raw = _costCtrl.text.trim();
    if (raw.isEmpty) return null;
    final value = double.tryParse(raw.replaceAll(',', '.'));
    if (value == null) return null;
    return CopFormatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    final title =
    widget.product == null ? 'Nuevo producto' : 'Editar producto';

    final form = Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration:
              const InputDecoration(labelText: 'Nombre *'),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration:
              const InputDecoration(labelText: 'Descripción'),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setInnerState) {
                      return TextFormField(
                        controller: _priceCtrl,
                        keyboardType:
                        const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Precio *',
                          helperText: _formattedPriceHelper(),
                        ),
                        onChanged: (_) => setInnerState(() {}),
                        validator: (v) {
                          final val = double.tryParse(
                            (v ?? '').replaceAll(',', '.'),
                          );
                          if (val == null || val < 0) {
                            return 'Precio inválido';
                          }
                          return null;
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setInnerState) {
                      return TextFormField(
                        controller: _costCtrl,
                        keyboardType:
                        const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Costo',
                          helperText: _formattedCostHelper(),
                        ),
                        onChanged: (_) => setInnerState(() {}),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MenuCategory>(
              value: _selectedCategory?.id == 0
                  ? null
                  : _selectedCategory,
              items: widget.categories
                  .map(
                    (c) => DropdownMenuItem<MenuCategory>(
                  value: c,
                  child: Text(c.name),
                ),
              )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Categoría (elige o escribe)',
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Nueva categoría (opcional)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                    const InputDecoration(labelText: 'Stock'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _lowStockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Umbral bajo stock',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Activo en el menú'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
    );

    final actions = [
      TextButton(
        onPressed:
        _saving ? null : () => Navigator.pop(context, false),
        child: const Text('CANCELAR'),
      ),
      ElevatedButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'GUARDANDO...' : 'GUARDAR'),
      ),
    ];

    if (isWide) {
      return AlertDialog(
        title: Text(title),
        content: form,
        actions: actions,
      );
    }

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
                    onPressed: _saving
                        ? null
                        : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(child: form),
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

// -----------------------------------------------------------------------------
// Gestión de categorías
// -----------------------------------------------------------------------------

class _CategoryManagementDialog extends StatefulWidget {
  const _CategoryManagementDialog({required this.categories});

  final List<MenuCategory> categories;

  @override
  State<_CategoryManagementDialog> createState() =>
      _CategoryManagementDialogState();
}

class _CategoryManagementDialogState
    extends State<_CategoryManagementDialog> {
  final ApiService _api = ApiService();
  late List<MenuCategory> _localCats;
  bool _saving = false;
  final TextEditingController _newCatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _localCats = List<MenuCategory>.from(widget.categories);
  }

  @override
  void dispose() {
    _newCatCtrl.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final name = _newCatCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    try {
      final created = await _api.createCategory(name);
      setState(() {
        _localCats.add(created);
        _newCatCtrl.clear();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear categoría: $e'),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _renameCategory(MenuCategory cat) async {
    final ctrl = TextEditingController(text: cat.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renombrar categoría'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
    if (newName == null || newName.isEmpty) return;

    setState(() => _saving = true);
    try {
      final updated = await _api.updateCategory(cat.id, newName);
      setState(() {
        final idx =
        _localCats.indexWhere((c) => c.id == cat.id);
        if (idx != -1) {
          _localCats[idx] = updated;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar categoría: $e'),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteCategory(MenuCategory cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: Text(
          '¿Eliminar la categoría "${cat.name}"?\n'
              'Los productos conservarán el nombre de la categoría como texto.',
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
    if (ok != true) return;

    setState(() => _saving = true);
    try {
      await _api.deleteCategory(cat.id);
      setState(() {
        _localCats.removeWhere((c) => c.id == cat.id);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al eliminar categoría: $e'),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Categorías de menú'),
      content: SizedBox(
        width: 400,
        height: 360,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCatCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nueva categoría',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _saving ? null : _addCategory,
                  child: const Text('AGREGAR'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _localCats.isEmpty
                  ? const Center(
                child: Text('No hay categorías aún.'),
              )
                  : ListView.builder(
                itemCount: _localCats.length,
                itemBuilder: (context, index) {
                  final c = _localCats[index];
                  return ListTile(
                    title: Text(c.name),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon:
                          const Icon(Icons.edit, size: 20),
                          onPressed: _saving
                              ? null
                              : () => _renameCategory(c),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: kError,
                          ),
                          onPressed: _saving
                              ? null
                              : () => _deleteCategory(c),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, true),
          child: const Text('CERRAR'),
        ),
      ],
    );
  }
}
