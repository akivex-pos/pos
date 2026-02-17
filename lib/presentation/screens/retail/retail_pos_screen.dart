import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/product_provider.dart';
import '../../providers/order_provider.dart';
import '../../../models/akivex/product.dart';
import '../../../models/akivex/order.dart';

/// Pantalla POS para RETAIL (Tiendas)
class RetailPOSScreen extends ConsumerStatefulWidget {
  const RetailPOSScreen({super.key});

  @override
  ConsumerState<RetailPOSScreen> createState() => _RetailPOSScreenState();
}

class _RetailPOSScreenState extends ConsumerState<RetailPOSScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final Map<int, int> _cart = {}; // productId -> quantity
  bool _showScanner = false;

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
    _barcodeController.dispose();
    super.dispose();
  }

  void _addToCart(Product product) {
    setState(() {
      _cart[product.id] = (_cart[product.id] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} agregado al carrito'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _removeFromCart(int productId) {
    setState(() {
      if (_cart[productId] != null) {
        if (_cart[productId]! > 1) {
          _cart[productId] = _cart[productId]! - 1;
        } else {
          _cart.remove(productId);
        }
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
    });
  }

  double _calculateTotal(List<Product> products) {
    double total = 0;
    for (final entry in _cart.entries) {
      final product = products.firstWhere((p) => p.id == entry.key);
      total += product.price * entry.value;
    }
    return total;
  }

  Future<void> _checkout() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El carrito está vacío')),
      );
      return;
    }

    // Crear orden (usando resourceId = 0 para retail sin recurso específico)
    await ref.read(orderProvider.notifier).createOrder(
          resourceId: 0,
        );

    // Agregar items
    for (final entry in _cart.entries) {
      await ref.read(orderProvider.notifier).addItemToCurrentOrder(
            productId: entry.key,
            quantity: entry.value,
          );
    }

    // Mostrar diálogo de pago
    if (!mounted) return;
    final method = await _showPaymentDialog();
    if (method == null) return;

    // Pagar
    await ref.read(orderProvider.notifier).payCurrentOrder(
          method: method,
          generateInvoice: false,
        );

    // Limpiar carrito
    _clearCart();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Venta completada exitosamente')),
    );
  }

  Future<PaymentMethod?> _showPaymentDialog() async {
    return showDialog<PaymentMethod>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Método de Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Efectivo'),
              onTap: () => Navigator.pop(context, PaymentMethod.cash),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Tarjeta'),
              onTap: () => Navigator.pop(context, PaymentMethod.card),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Transferencia'),
              onTap: () => Navigator.pop(context, PaymentMethod.transferencia),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Nequi'),
              onTap: () => Navigator.pop(context, PaymentMethod.nequi),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Daviplata'),
              onTap: () => Navigator.pop(context, PaymentMethod.daviplata),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Bancolombia'),
              onTap: () => Navigator.pop(context, PaymentMethod.bancolombia),
            ),
          ],
        ),
      ),
    );
  }

  void _scanBarcode(String barcode) {
    final products = ref.read(productProvider).products;
    final product = products.where((p) => p.barcode == barcode).firstOrNull;

    if (product != null) {
      _addToCart(product);
      setState(() {
        _showScanner = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto no encontrado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final products = productState.products;

    // Filtrar productos
    final filteredProducts = products.where((p) {
      final query = _searchController.text.toLowerCase();
      return p.name.toLowerCase().contains(query) ||
          (p.barcode?.toLowerCase().contains(query) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Retail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => setState(() => _showScanner = !_showScanner),
            tooltip: 'Escanear código de barras',
          ),
        ],
      ),
      body: _showScanner ? _buildScanner() : _buildPOS(filteredProducts),
      bottomNavigationBar: _buildCartSummary(products),
    );
  }

  Widget _buildScanner() {
    return MobileScanner(
      onDetect: (capture) {
        final List<Barcode> barcodes = capture.barcodes;
        for (final barcode in barcodes) {
          if (barcode.rawValue != null) {
            _scanBarcode(barcode.rawValue!);
            break;
          }
        }
      },
    );
  }

  Widget _buildPOS(List<Product> products) {
    return Row(
      children: [
        // Lista de productos
        Expanded(
          flex: 2,
          child: Column(
            children: [
              // Búsqueda
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Buscar producto o código',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              // Grid de productos
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _buildProductCard(product);
                  },
                ),
              ),
            ],
          ),
        ),
        // Carrito
        Expanded(
          flex: 1,
          child: _buildCart(products),
        ),
      ],
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      child: InkWell(
        onTap: () => _addToCart(product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag, size: 48),
              const SizedBox(height: 8),
              Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '\$${product.price.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16,
                ),
              ),
              if (product.stock != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Stock: ${product.stock}',
                  style: TextStyle(
                    fontSize: 12,
                    color: product.stock! < 10 ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCart(List<Product> products) {
    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primary,
            child: const Row(
              children: [
                Icon(Icons.shopping_cart, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Carrito',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _cart.isEmpty
                ? const Center(
                    child: Text('Carrito vacío'),
                  )
                : ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (context, index) {
                      final productId = _cart.keys.elementAt(index);
                      final quantity = _cart[productId]!;
                      final product = products.firstWhere((p) => p.id == productId);

                      return ListTile(
                        title: Text(product.name),
                        subtitle: Text('\$${product.price.toStringAsFixed(0)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _removeFromCart(productId),
                            ),
                            Text('$quantity'),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => _addToCart(product),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartSummary(List<Product> products) {
    final total = _calculateTotal(products);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total'),
                Text(
                  '\$${total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _cart.isEmpty ? null : _checkout,
            icon: const Icon(Icons.payment),
            label: const Text('PAGAR'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
