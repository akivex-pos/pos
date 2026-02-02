import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../api_service.dart';
import '../../models/profitability_report.dart';

class ProfitabilityAnalysisScreen extends StatefulWidget {
  const ProfitabilityAnalysisScreen({super.key});

  @override
  State<ProfitabilityAnalysisScreen> createState() =>
      _ProfitabilityAnalysisScreenState();
}

class _ProfitabilityAnalysisScreenState
    extends State<ProfitabilityAnalysisScreen> {
  final ApiService _apiService = ApiService();
  late Future<ProfitabilityReport> _reportFuture;

  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _fetchReport();
  }

  void _fetchReport() {
    setState(() {
      _reportFuture = _apiService.getProfitabilityReport(
        dateRange: _selectedDateRange,
      );
    });
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _selectedDateRange,
    );
    if (newDateRange != null) {
      setState(() {
        _selectedDateRange = newDateRange;
      });
      _fetchReport();
    }
  }

  bool _hasAnyData(ProfitabilityReport report) {
    return report.totalRevenue > 0 ||
        report.totalCost > 0 ||
        report.totalInventoryValue > 0 ||
        report.top5ProfitableProducts.isNotEmpty ||
        report.allProductMargins.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Análisis de Rentabilidad')),
      body: RefreshIndicator(
        onRefresh: () async => _fetchReport(),
        child: FutureBuilder<ProfitabilityReport>(
          future: _reportFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildShimmerLoading();
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('No se pudieron cargar los datos.'),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text('No hay datos disponibles para este periodo.'),
              );
            }

            final report = snapshot.data!;

            // Si el backend respondió pero no hay datos reales
            if (!_hasAnyData(report)) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildDateFilter(context),
                  const SizedBox(height: 20),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Aún no hay datos suficientes de ventas para calcular la rentabilidad en este rango de fechas.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildDateFilter(context),
                const SizedBox(height: 20),
                _buildSummaryCards(report),
                const SizedBox(height: 24),
                _buildTop5Section(report.top5ProfitableProducts),
                const SizedBox(height: 24),
                _buildAllProductsSection(report.allProductMargins),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateFilter(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    return Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: const Text('Rango de Fechas'),
        subtitle: Text(
          '${dateFormat.format(_selectedDateRange.start)} - '
              '${dateFormat.format(_selectedDateRange.end)}',
        ),
        onTap: () => _selectDateRange(context),
      ),
    );
  }

  Widget _buildSummaryCards(ProfitabilityReport report) {
    final currencyFormat =
    NumberFormat.currency(locale: 'es_CO', symbol: '\$');

    // Margen promedio: si no hay revenue, mostrar mensaje en vez de 0%
    String avgMarginText;
    if (report.totalRevenue <= 0) {
      avgMarginText = 'Sin datos suficientes';
    } else {
      // asumo que averageBusinessMargin viene ya en 0–100
      final margin =
      report.averageBusinessMargin == 0 && report.profitMargin > 0
          ? report.profitMargin
          : report.averageBusinessMargin;
      avgMarginText = '${margin.toStringAsFixed(1)}%';
    }

    // Plato estrella: si no hay top5, muestra mensaje
    String starProductText;
    if (report.top5ProfitableProducts.isEmpty &&
        (report.starProduct == 'N/A' || report.starProduct.isEmpty)) {
      starProductText =
      'Aún no hay suficientes datos para determinar un plato estrella';
    } else {
      starProductText = report.starProduct;
    }

    return Column(
      children: [
        _SummaryCard(
          title: 'Inversión Total en Inventario',
          value: currencyFormat.format(report.totalInventoryValue),
          icon: Icons.inventory,
          color: Colors.blue,
        ),
        _SummaryCard(
          title: 'Margen Promedio del Negocio',
          value: avgMarginText,
          icon: Icons.pie_chart,
          color: Colors.purple,
        ),
        _SummaryCard(
          title: 'Plato Estrella',
          value: starProductText,
          icon: Icons.star,
          color: Colors.amber,
        ),
      ],
    );
  }

  Widget _buildTop5Section(List<ProductProfit> top5) {
    if (top5.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Aún no hay datos suficientes de ventas para calcular rentabilidad de productos.',
          ),
        ),
      );
    }

    return _buildTop5Chart(top5);
  }

  Widget _buildTop5Chart(List<ProductProfit> top5) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Top 5 Productos Más Rentables (Ganancia Neta)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: top5.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: data.totalNetProfit,
                          color: Colors.indigo,
                          width: 20,
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= top5.length) {
                            return const SizedBox.shrink();
                          }
                          final name = top5[idx].productName;
                          final shortName =
                          name.length > 4 ? name.substring(0, 4) : name;
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              shortName,
                              style: const TextStyle(
                                fontSize: 10,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllProductsSection(List<ProductProfit> allMargins) {
    if (allMargins.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Aún no hay datos suficientes para mostrar márgenes por producto.',
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Márgenes por Producto',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Divider(),
        _buildAllProductsList(allMargins),
      ],
    );
  }

  Widget _buildAllProductsList(List<ProductProfit> allMargins) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: allMargins.length,
      itemBuilder: (context, index) {
        final item = allMargins[index];

        Color badgeColor;
        if (item.profitMarginPercentage > 30) {
          badgeColor = Colors.green;
        } else if (item.profitMarginPercentage >= 15) {
          badgeColor = Colors.amber;
        } else {
          badgeColor = Colors.red;
        }

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: badgeColor,
              child: Text(
                '${item.profitMarginPercentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(item.productName),
            subtitle: Text(
              'Ganancia real por unidad: '
                  '\$${item.profitPerUnit.toStringAsFixed(0)}',
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 70,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 20),
          ),
          Container(
            height: 80,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 8),
          ),
          Container(
            height: 80,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 8),
          ),
          Container(
            height: 80,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 24),
          ),
          Container(
            height: 300,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 40),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
