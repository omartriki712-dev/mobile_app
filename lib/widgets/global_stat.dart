import 'package:flutter/material.dart';
import 'package:mobile_app/services/invoice_service.dart';
import 'package:mobile_app/widgets/stat_card.dart';
import 'package:mobile_app/widgets/skeletons/global_stats_skeleton.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

class GlobalStats extends StatefulWidget {
  final int selectedYear;
  const GlobalStats({super.key, required this.selectedYear});

  @override
  State<GlobalStats> createState() => _GlobalStatsState();
}

class _GlobalStatsState extends State<GlobalStats> {
  late Map<String, dynamic> statistics;
  late InvoiceService invoiceService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    invoiceService = Provider.of<InvoiceService>(context, listen: false);
    if (mounted) {
      invoiceService.getGlobalStats(widget.selectedYear).then((data) {
        setState(() {
          _isLoading = false;
          statistics = data;
        });
      });
    }
  }

  @override
  void didUpdateWidget(GlobalStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    setState(() {
      _isLoading = true;
    });
    if (oldWidget.selectedYear != widget.selectedYear) {
      invoiceService.getGlobalStats(widget.selectedYear).then((data) {
        setState(() {
          _isLoading = false;
          statistics = data;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const GlobalStatsSkeleton();
    }

    final totalAmount = statistics['totalAmount'].toDouble();
    final netAmount = statistics['netAmount'].toDouble();
    final totalVat = statistics['totalVat'].toDouble();
    final monthsData = statistics['months'] as Map<String, dynamic>;

    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final barGroups = monthNames.asMap().entries.map((entry) {
      final monthIndex = entry.key;
      final monthName = entry.value;
      final value = (monthsData[monthName] as num).toDouble();

      return BarChartGroupData(
        x: monthIndex,
        barRods: [
          BarChartRodData(
            toY: value,
            color: Colors.lightBlue,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    }).toList();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.0,
              children: [
                StatCard(
                  title: 'Total Amount',
                  amount: totalAmount.toDouble(),
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Net Amount',
                  amount: netAmount.toDouble(),
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Total VAT',
                  amount: totalVat.toDouble(),
                  color: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              height: 300,
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 16.0,
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _calculateMaxY(monthsData),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(),
                    touchCallback: (FlTouchEvent event, barTouchResponse) {},
                    handleBuiltInTouches: true,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xff7589a2),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < monthNames.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 12.0),
                              child: Text(
                                monthNames[index].substring(0, 3),
                                style: const TextStyle(
                                  color: Color(0xff7589a2),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                  gridData: FlGridData(show: true),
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

  double _calculateMaxY(Map<String, dynamic> monthsData) {
    final maxValue = monthsData.values
        .map((v) => (v as num).toDouble())
        .reduce((a, b) => a > b ? a : b);
    return maxValue == 0 ? 100.00 : maxValue * 1.2;
  }
}
