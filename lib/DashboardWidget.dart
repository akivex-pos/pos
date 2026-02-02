// lib/DashboardWidget.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'sales_summary_model.dart';

class DashboardWidget extends StatelessWidget {
  final SalesSummary summary;

  const DashboardWidget({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: r'$',
      decimalDigits: 0,
    );

    return Column(
      children: [
        // 1. Alertas de inventario
        if (summary.lowStockCount > 0)
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.red),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ALERTA: ${summary.lowStockCount} ingredientes con stock bajo.',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // 2. Tarjetas de resumen
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Fila superior: Ventas totales y Órdenes
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Venta Total',
                      currencyFormat.format(summary.totalSales),
                      Colors.green,
                      Icons.monetization_on,
                      isLarge: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      'Órdenes',
                      '${summary.orderCount}',
                      Colors.orange,
                      Icons.receipt_long,
                      isLarge: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Fila inferior: Desglose por método de pago
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Efectivo',
                      currencyFormat.format(summary.cashSales),
                      Colors.blue,
                      Icons.payments,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _buildStatCard(
                      'Tarjeta',
                      currencyFormat.format(summary.cardSales),
                      Colors.purple,
                      Icons.credit_card,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _buildStatCard(
                      'Transf.',
                      currencyFormat.format(summary.transferSales),
                      Colors.teal,
                      Icons.account_balance,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      Color color,
      IconData icon, {
        bool isLarge = false,
      }) {
    return Container(
      padding: EdgeInsets.all(isLarge ? 16 : 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: isLarge ? 30 : 20),
          SizedBox(height: isLarge ? 10 : 5),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: isLarge ? 14 : 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: isLarge ? 22 : 16,
            ),
          ),
        ],
      ),
    );
  }
}
