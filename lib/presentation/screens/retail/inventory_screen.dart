import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/product_provider.dart';
import '../../../models/akivex/product.dart';

/// Pantalla de Inventario para RETAIL
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterType = 'ALL'; // ALL, LOW_STOCK, OUT_OF_STOCK

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productProvider.notifier).loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filterProducts(List<Product> products) {
    var filtered = products.where((p) {
      final query = _searchController.text.toLowerCase();
      return p.name.toLowerCase().contains(query) ||
          (p.barcode?.toLowerCase().contains(query) ?? false);
    }).toList();

    // Filtrar por stock
    if (_filterType == 'LOW_STOCK') {
      filtered = filtered.where((p) => p.stock != null && p.stock! < 10).toList();
    } else if (_filterType == 'OUT_OF_STOCK') {
      filtered = filtered.where((p) => p.stock != null && p.stock! == 0).toList();
    }

    return filtered;
  }

  Future<void> _adjustStock(Product product) async {
    final controller = TextEditingController(text: product.stock?.toString() ?? '0');

    final newStock = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajustar Stock: ${product.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Cantidad',
            suffixText: 'unidades',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              Navigator.pop(context, value);
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );

    if (newStock != null) {
      // Actualizar producto con nuevo stock
      final updatedProduct = Product(
        id: product.id,
        name: product.name,
        price: product.price,
        type: product.type,
        stock: newStock,
        barcode: product.barcode,
        description: product.description,
        lowStockThreshold: product.lowStockThreshold,
        companyId: product.companyId,
        categoryId: product.categoryId,
        categoryName: product.categoryName,
        imageUrl: product.imageUrl,
        supplierId: product.supplierId,
        sku: product.sku,
        lastPurchasePrice: product.lastPurchasePrice,
        averageCost: product.averageCost,
        recipeItems: product.recipeItems,
      );

      await ref.read(productProvider.notifier).updateProduct(
            product.id,
            updatedProduct,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stock actualizado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final products = _filterProducts(productState.products);

    // Estadísticas
    final totalProducts = productState.products.length;
    final lowStock = productState.products.where((p) => p.stock != null && p.stock! < 10).length;
    final outOfStock = productState.products.where((p) => p.stock != null && p.stock! == 0).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(productProvider.notifier).loadProducts(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Estadísticas
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Productos',
                    totalProducts.toString(),
                    Icons.inventory,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Stock Bajo',
                    lowStock.toString(),
                    Icons.warning,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Sin Stock',
                    outOfStock.toString(),
                    Icons.error,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ),

          // Búsqueda y filtros
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar producto',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _filterType,
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('Todos')),
                    DropdownMenuItem(value: 'LOW_STOCK', child: Text('Stock Bajo')),
                    DropdownMenuItem(value: 'OUT_OF_STOCK', child: Text('Sin Stock')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _filterType = value);
                    }
                  },
                ),
              ],
            ),
          ),

          // Lista de productos
          Expanded(
            child: productState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                    ? const Center(child: Text('No hay productos'))
                    : ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return _buildProductTile(product);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTile(Product product) {
    final stock = product.stock ?? 0;
    final isLowStock = stock < 10;
    final isOutOfStock = stock == 0;

    Color stockColor = Colors.green;
    if (isOutOfStock) {
      stockColor = Colors.red;
    } else if (isLowStock) {
      stockColor = Colors.orange;
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: stockColor.withOpacity(0.2),
        child: Icon(Icons.inventory_2, color: stockColor),
      ),
      title: Text(product.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Precio: \$${product.price.toStringAsFixed(0)}'),
          if (product.barcode != null) Text('Código: ${product.barcode}'),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                stock.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: stockColor,
                ),
              ),
              const Text('unidades', style: TextStyle(fontSize: 10)),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _adjustStock(product),
          ),
        ],
      ),
    );
  }
}
