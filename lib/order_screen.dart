// lib/order_screen.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api_service.dart';
import 'models/auth_user.dart';
import 'order_item_model.dart';
import 'product_model.dart';
import 'services/auth_service.dart';
import 'table_model.dart';
import 'checkout_screen.dart';
import 'utils/cop_formatter.dart';

class OrderScreen extends StatefulWidget {
  final RestaurantTable table;
  const OrderScreen({super.key, required this.table});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final ApiService apiService = ApiService();

  Map<String, dynamic>? _order;
  List<Product> _products = [];
  String _selectedCategory = 'TODAS';
  String _searchQuery = '';
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  int? get _orderId => _order?['id'] as int?;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      final products = await apiService.getProducts();
      _products = products;
      await _loadOrderDetails();
    } catch (e) {
      _showError('Error al cargar datos iniciales: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadOrderDetails() async {
    try {
      final orderData = await apiService.getOrderDetails(widget.table.id);
      setState(() => _order = orderData);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        setState(() => _order = null);
      } else {
        _showError('Error al cargar la orden: ${e.message}');
      }
    } catch (e) {
      _showError('Error inesperado al cargar la orden: $e');
    }
  }

  Future<void> _createOrderAndAddItem(Product product, int quantity) async {
    setState(() => _isLoading = true);
    try {
      final newItem = OrderItemRequest(
        productId: product.id!,
        quantity: quantity,
        observation: '',
      );
      await apiService.addProductToOrder(widget.table.id, newItem);
      await _loadInitialData();
    } catch (e) {
      _showError('Error al crear la orden: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addProduct(Product product) async {
    final qty = await _showQuantityDialog(product);
    if (qty == null || qty <= 0) return;

    setState(() => _isLoading = true);
    try {
      final newItem = OrderItemRequest(
        productId: product.id!,
        quantity: qty,
        observation: '',
      );

      if (_orderId == null) {
        await _createOrderAndAddItem(product, qty);
      } else {
        await apiService.addProductToOrder(widget.table.id, newItem);
        await _loadOrderDetails();
      }
    } catch (e) {
      _showError('Error al añadir producto: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<int?> _showQuantityDialog(Product product) async {
    final controller = TextEditingController(text: '1');
    int current = 1;

    return showDialog<int>(
      context: context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: scheme.primary,
                onPressed: () {
                  if (current > 1) {
                    current--;
                    controller.text = current.toString();
                    setState(() {});
                  }
                },
              ),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    if (parsed != null && parsed > 0) {
                      current = parsed;
                    }
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: scheme.primary,
                onPressed: () {
                  current++;
                  controller.text = current.toString();
                  setState(() {});
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () {
                final parsed = int.tryParse(controller.text.trim());
                if (parsed == null || parsed <= 0) {
                  Navigator.pop(context, null);
                } else {
                  Navigator.pop(context, parsed);
                }
              },
              child: const Text('AGREGAR'),
            ),
          ],
        );
      },
    );
  }

  void _openCheckout() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          contextLabel: 'Mesa ${widget.table.number}',
          tableId: widget.table.id,
        ),
      ),
    )
        .then((_) => _loadInitialData());
  }

  void _showError(String message) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: scheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final CurrentUser? user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.table.number}'),
        actions: [
          if (_orderId != null)
            IconButton(
              icon: const Icon(Icons.receipt_long),
              tooltip: 'Ver cuenta / cobrar',
              onPressed: _openCheckout,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(user),
    );
  }

  Widget _buildContent(CurrentUser? user) {
    if (_order == null) {
      return Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Crear Nueva Orden'),
          onPressed: () {
            if (_products.isNotEmpty) {
              _createOrderAndAddItem(_products.first, 1);
            } else {
              _showError('No hay productos para crear una orden.');
            }
          },
        ),
      );
    }

    Iterable<Product> filtered = _products;
    if (_selectedCategory != 'TODAS') {
      filtered = filtered.where((p) => p.category == _selectedCategory);
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where(
            (p) =>
        p.name.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q),
      );
    }
    final filteredProducts = filtered.toList();

    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Buscar producto',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final cat in {
                'TODAS',
                ..._products
                    .map((p) => p.category)
                    .where((c) => c.isNotEmpty),
              })
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategory = cat);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 2;
              if (constraints.maxWidth >= 1200) {
                crossAxisCount = 5;
              } else if (constraints.maxWidth >= 900) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth >= 600) {
                crossAxisCount = 3;
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 4 / 3,
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  return _ProductCard(
                    product: product,
                    onTap: () => _addProduct(product),
                    colorScheme: scheme,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final bool canSell = product.stock > 0;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.category,
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.primary.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Center(
                child: Text(
                  product.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              CopFormatter.format(product.price),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.secondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            ElevatedButton(
              onPressed: canSell ? onTap : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                canSell ? Colors.orange : Colors.grey[300],
                minimumSize: const Size.fromHeight(32),
              ),
              child: Text(canSell ? 'Añadir' : 'Agotado'),
            ),
          ],
        ),
      ),
    );
  }
}
