import 'package:flutter/material.dart';

import '../../api_service.dart';
import '../../product_model.dart';
import 'product_form_screen.dart';

class InventoryManagementScreen extends StatefulWidget {
  final String? highlightProductId; // Para deep linking

  const InventoryManagementScreen({super.key, this.highlightProductId});

  @override
  State<InventoryManagementScreen> createState() =>
      _InventoryManagementScreenState();
}

class _InventoryManagementScreenState
    extends State<InventoryManagementScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Product>> _productsFuture;

  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  String _selectedCategory = 'TODAS';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _searchController.addListener(_filterProducts);

    if (widget.highlightProductId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchController.text = widget.highlightProductId!;
        _filterProducts();
      });
    }
  }

  void _fetchProducts() {
    _productsFuture = _apiService.getProducts();
    _productsFuture.then((products) {
      if (!mounted) return;
      setState(() {
        _allProducts = products;
        _filterProducts();
      });
    }).catchError((_) {
      if (mounted) setState(() {});
    });
    setState(() {}); // refresca FutureBuilder
  }

  void _filterProducts() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((product) {
        final cat = product.category;
        final matchesCategory =
            _selectedCategory == 'TODAS' || cat == _selectedCategory;
        final matchesQuery =
            product.name.toLowerCase().contains(query) ||
                (product.id?.toString() ?? '') == query;
        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _onCategoryChanged(String? newCategory) {
    if (newCategory == null) return;
    setState(() {
      _selectedCategory = newCategory;
    });
    _filterProducts();
  }

  Future<void> _onStatusChanged(Product product, bool isActive) async {
    if (product.id == null) return;
    try {
      await _apiService.updateProductStatus(product.id!, isActive);
      _fetchProducts();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${product.name} ha sido ${isActive ? "activado" : "desactivado"}.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _navigateToForm({Product? product}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );
    if (result == true) {
      _fetchProducts();
    }
  }

  void _showAdjustStockDialog(Product product) {
    if (product.id == null) return;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajustar Stock de ${product.name}'),
        content: TextField(
          controller: controller,
          keyboardType:
          const TextInputType.numberWithOptions(signed: true),
          decoration: const InputDecoration(
            labelText: 'Cantidad a añadir/restar',
            hintText: 'Ej: 10 para añadir, -5 para restar',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = int.tryParse(controller.text.trim());
              if (amount == null) return;

              try {
                await _apiService.adjustStock(product.id!, amount);
                if (!mounted) return;
                Navigator.pop(context);
                _fetchProducts();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Stock actualizado.'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: ${e.toString()}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Confirmar Ajuste'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterProducts);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: _fetchProducts,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle),
            tooltip: 'Añadir Producto',
            onPressed: () => _navigateToForm(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _fetchProducts(),
        child: FutureBuilder<List<Product>>(
          future: _productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                _allProducts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError && _allProducts.isEmpty) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            }

            final categories = [
              'TODAS',
              ..._allProducts.map((p) => p.category).toSet(),
            ];

            return Column(
              children: [
                _buildFilterBar(categories),
                if (_filteredProducts.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text('No se encontraron productos.'),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: _filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = _filteredProducts[index];
                        return _buildProductCard(product);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterBar(List<String> categories) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar producto por nombre o ID...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: categories
                  .map(
                    (cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                ),
              )
                  .toList(),
              onChanged: _onCategoryChanged,
              decoration:
              const InputDecoration(border: OutlineInputBorder()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final bool isLowStock = product.stock <= product.lowStockThreshold;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: Column(
        children: [
          ListTile(
            onTap: () => _navigateToForm(product: product),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(product.category),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  'Costo: \$${product.lastPurchasePrice.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Stock: '),
                    Text(
                      product.stock.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isLowStock ? Colors.red : null,
                      ),
                    ),
                    if (isLowStock)
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Badge(
                          label: Text('BAJO'),
                          backgroundColor: Colors.red,
                        ),
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_shopping_cart,
                        color: Colors.blueGrey,
                      ),
                      tooltip: 'Ajustar Stock',
                      onPressed: () => _showAdjustStockDialog(product),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      product.active ? 'Activo' : 'Inactivo',
                      style: TextStyle(
                        color: product.active ? Colors.blue : Colors.grey,
                      ),
                    ),
                    Switch(
                      value: product.active,
                      onChanged: (value) =>
                          _onStatusChanged(product, value),
                      activeColor: Colors.blue,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
