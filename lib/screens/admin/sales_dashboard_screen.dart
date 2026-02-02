import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../api_service.dart';
import '../../models/stock_prediction.dart';
import '../../sales_summary_model.dart';
import '../../widgets/smart_alert_card.dart';

class SalesDashboardScreen extends StatefulWidget {
  const SalesDashboardScreen({super.key});

  @override
  State<SalesDashboardScreen> createState() => _SalesDashboardScreenState();
}

class _SalesDashboardScreenState extends State<SalesDashboardScreen> {
  final ApiService _apiService = ApiService();

  late Future<Map<String, dynamic>> _dashboardDataFuture;

  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );

  final NumberFormat _currencyFormat =
  NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    _refreshDashboardData();
  }

  void _refreshDashboardData() {
    setState(() {
      _dashboardDataFuture = _loadDashboardData();
    });
  }

  Future<Map<String, dynamic>> _loadDashboardData() async {
    final summary =
    await _apiService.getSalesSummary(dateRange: _selectedDateRange);
    final predictions = await _apiService.getStockPredictions();
    return {
      'summary': summary,
      'predictions': predictions,
    };
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _selectedDateRange,
    );

    if (newDateRange == null) return;

    setState(() {
      _selectedDateRange = newDateRange;
    });
    _refreshDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de Ventas'),
        backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshDashboardData();
          await _dashboardDataFuture;
        },
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildDateFilter(context),
            const SizedBox(height: 20),
            FutureBuilder<Map<String, dynamic>>(
              future: _dashboardDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return _buildShimmerLoading();
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Error al cargar los datos: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('No hay datos disponibles.'),
                    ),
                  );
                }

                final data = snapshot.data!;
                final summary = data['summary'] as SalesSummary;
                final predictions =
                    (data['predictions'] as List<StockPrediction>?) ??
                        <StockPrediction>[];

                final bool hasNoSalesAndNoAlerts =
                    summary.totalSales == 0 && predictions.isEmpty;

                if (hasNoSalesAndNoAlerts) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text(
                        'No se encontraron ventas ni alertas en el rango de fechas seleccionado.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (predictions.isNotEmpty) ...[
                      const Text(
                        'Alertas Inteligentes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...predictions.map(
                            (prediction) => SmartAlertCard(
                          prediction: prediction,
                          adminName: 'Admin',
                          onOrderCreated: _refreshDashboardData,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    const Text(
                      'Resumen de Ventas',
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildStatCards(summary),
                    const SizedBox(height: 20),
                    _buildBarChart(summary),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilter(BuildContext context) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.calendar_today, color: Colors.indigo),
        title: const Text(
          'Rango de Fechas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${_dateFormat.format(_selectedDateRange.start)} '
              '- ${_dateFormat.format(_selectedDateRange.end)}',
        ),
        trailing: const Icon(Icons.arrow_drop_down),
        onTap: () => _selectDateRange(context),
      ),
    );
  }

  Widget _buildStatCards(SalesSummary summary) {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.monetization_on,
              color: Colors.green,
              size: 30,
            ),
            title: const Text('Venta Total'),
            trailing: Text(
              _currencyFormat.format(summary.totalSales),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.receipt_long,
              color: Colors.orange,
              size: 30,
            ),
            title: const Text('Total Órdenes'),
            trailing: Text(
              summary.orderCount.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.show_chart,
              color: Colors.blue,
              size: 30,
            ),
            title: const Text('Promedio por Orden'),
            trailing: Text(
              _currencyFormat.format(summary.averageTicket),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(SalesSummary summary) {
    final double maxY = summary.totalSales > 0
        ? summary.totalSales * 1.2
        : 100;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Ventas por Método de Pago',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) =>
                            _buildBottomTitle(value, meta),
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _buildBarGroupData(
                      x: 0,
                      y: summary.cashSales,
                      color: Colors.blue.shade400,
                    ),
                    _buildBarGroupData(
                      x: 1,
                      y: summary.cardSales,
                      color: Colors.purple.shade400,
                    ),
                    _buildBarGroupData(
                      x: 2,
                      y: summary.transferSales,
                      color: Colors.teal.shade400,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomTitle(double value, TitleMeta meta) {
    const style = TextStyle(fontSize: 10);
    String text;

    switch (value.toInt()) {
      case 0:
        text = 'Efectivo';
        break;
      case 1:
        text = 'Tarjeta';
        break;
      case 2:
        text = 'Transf.';
        break;
      default:
        text = '';
        break;
    }

    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Text(text, style: style),
    );
  }

  BarChartGroupData _buildBarGroupData({
    required int x,
    required double y,
    required Color color,
  }) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24,
            width: 200,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
          ),
          Container(
            height: 120,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 24),
            color: Colors.white,
          ),
          Container(
            height: 24,
            width: 200,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
          ),
          Container(
            height: 80,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            color: Colors.white,
          ),
          Container(
            height: 80,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            color: Colors.white,
          ),
          Container(
            height: 250,
            width: double.infinity,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
