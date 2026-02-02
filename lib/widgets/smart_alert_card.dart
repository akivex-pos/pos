// lib/widgets/smart_alert_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api_service.dart';
import '../models/stock_prediction.dart';
import '../main.dart'; // kError, kBgNeutral, kTextPrimary, kTextSecondary

class SmartAlertCard extends StatefulWidget {
  final StockPrediction prediction;
  final String adminName;
  final VoidCallback onOrderCreated;

  const SmartAlertCard({
    super.key,
    required this.prediction,
    required this.onOrderCreated,
    this.adminName = 'Admin',
  });

  @override
  State<SmartAlertCard> createState() => _SmartAlertCardState();
}

class _SmartAlertCardState extends State<SmartAlertCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  bool _isOrdering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.orange.shade100,
      end: Colors.orange.shade300,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showReorderBottomSheet() {
    if (widget.prediction.supplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este producto no tiene un proveedor asignado.'),
          backgroundColor: kError,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Confirmar Orden de Compra',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ListTile(
                dense: true,
                title: const Text('Producto'),
                trailing: Text(
                  widget.prediction.productName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                dense: true,
                title: const Text('Proveedor'),
                trailing: Text(
                  widget.prediction.supplier!.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                dense: true,
                title: const Text('Cantidad sugerida'),
                trailing: Text(
                  widget.prediction.suggestedReorderQuantity.toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              if (_isOrdering)
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(width: 16),
                    Text('Generando orden...'),
                  ],
                )
              else
                ElevatedButton.icon(
                  onPressed: _confirmReorder,
                  icon: const Icon(Icons.inventory),
                  label: const Text('CONFIRMAR Y ENVIAR ORDEN'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReorder() async {
    if (widget.prediction.productId == 0) return;

    setState(() => _isOrdering = true);
    Navigator.pop(context); // cierra bottom sheet

    try {
      await ApiService().reorderProduct(
        widget.prediction.productId,
        widget.prediction.suggestedReorderQuantity,
      );

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('✅ Éxito'),
          content: Text(
            'Orden de compra enviada exitosamente a '
                '${widget.prediction.supplier!.name}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      widget.onOrderCreated();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al generar orden: $e'),
          backgroundColor: kError,
        ),
      );
    } finally {
      if (mounted) setState(() => _isOrdering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pred = widget.prediction;

    // Mensaje humanizado usando salesVelocity y estimatedDepletionTime
    final etaFormat = DateFormat('hh:mm a', 'es_CO')
        .format(pred.estimatedDepletionTime);
    final humanMessage =
        '${widget.adminName}, vendes ${pred.salesVelocity.toStringAsFixed(1)} '
        'unidades/h. Te quedarás sin ${pred.productName} a las $etaFormat.';

    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Card(
          color: _colorAnimation.value,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(
              color: Colors.orange,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pred.productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: kTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Mensaje humanizado
                Text(
                  humanMessage,
                  style: const TextStyle(
                    color: kTextSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                // Datos numéricos clave
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Velocidad: ${pred.salesVelocity.toStringAsFixed(1)} u/h',
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextPrimary,
                      ),
                    ),
                    Text(
                      'Pérdida potencial: \$${pred.potentialLoss.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextPrimary,
                      ),
                    ),
                    Text(
                      'Reorden sugerido: ${pred.suggestedReorderQuantity}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: kTextPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _showReorderBottomSheet,
                    icon: const Icon(Icons.inventory),
                    label: const Text('Pedir al Proveedor'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
