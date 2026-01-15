import 'package:flutter/material.dart';
import 'package:mobile_app/schema/supplier.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_app/services/supplier_service.dart';
import 'package:mobile_app/widgets/skeletons/chart_and_list_skeleton.dart';

class SupplierStats extends StatefulWidget {
  final int selectedYear;

  const SupplierStats({super.key, required this.selectedYear});

  @override
  State<SupplierStats> createState() => _SupplierStatsState();
}

class _SupplierStatsState extends State<SupplierStats> {
  bool _isLoading = true;
  List<Supplier> _supplierExpenses = [];

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  @override
  void didUpdateWidget(SupplierStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear) {
      _fetchStats();
    }
  }

  Future<void> _fetchStats() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final supplierService = Provider.of<SupplierService>(
        context,
        listen: false,
      );
      final stats = await supplierService.getSuppliers(
        params: {'year': widget.selectedYear},
      );
      if (mounted) {
        setState(() {
          _supplierExpenses = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching supplier stats: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ChartAndListSkeleton();
    }

    if (_supplierExpenses.isEmpty) {
      return const Center(child: Text('No data available for this year.'));
    }

    final double maxY =
        _supplierExpenses
            .map((e) => (e.totalAmount as num).toDouble())
            .fold(0.0, (max, current) => max > current ? max : current) *
            1.2;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Expenses by Supplier (${widget.selectedYear})',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final supplier = _supplierExpenses[groupIndex];
                        return BarTooltipItem(
                          '${supplier.name}\n',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: '\$${rod.toY.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < _supplierExpenses.length) {
                            return Text(
                              _supplierExpenses[index].name,
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            );
                          }
                          return const Text('');
                        },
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
                  barGroups: List.generate(
                    _supplierExpenses.length,
                        (index) => BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: (_supplierExpenses[index].totalAmount as num)
                              .toDouble(),
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(4),
                          width: 25,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.table_chart),
                  label: const Text('Excel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
