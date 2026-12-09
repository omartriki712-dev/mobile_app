import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/components/stat_card.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/global_stats_skeleton.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/currency_selection_dialog.dart';

class GlobalStats extends StatefulWidget {
  final int selectedYear;
  const GlobalStats({super.key, required this.selectedYear});

  @override
  State<GlobalStats> createState() => _GlobalStatsState();
}

class _GlobalStatsState extends State<GlobalStats> {
  late Map<String, dynamic> statistics;
  late InvoicesActions invoiceService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    invoiceService = Provider.of<InvoicesActions>(context, listen: false);
    if (mounted) {
      invoiceService.getGlobalStats(widget.selectedYear).then((data) {
        debugPrint(data.toString());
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
    invoiceService.getGlobalStats(widget.selectedYear).then((data) {
      setState(() {
        _isLoading = false;
        statistics = data;
      });
    });
  }

  Future<void> _handleExport(String type) async {
    final currency = await showCurrencySelectionDialog(context);
    if (currency != null && mounted) {
      try {
        final filePath = await invoiceService.exportInvoices(currency, type);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Exported to: $filePath')));
        }
      } catch (e) {
        debugPrint('Export failed: $e');
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
        }
      }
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
              height:
                  400, // Increased height for better visibility of horizontal bars
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 16.0,
              ),
              child: RotatedBox(
                quarterTurns: 1,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _calculateMaxY(monthsData),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        rotateAngle: -90,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            rod.toY.toStringAsFixed(2),
                            const TextStyle(color: Colors.white),
                          );
                        },
                      ),
                      touchCallback: (FlTouchEvent event, barTouchResponse) {},
                      handleBuiltInTouches: true,
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize:
                              60, // Increased reserved size for month names
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < monthNames.length) {
                              return RotatedBox(
                                quarterTurns: -1,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Text(
                                    monthNames[index].substring(0, 3),
                                    style: const TextStyle(
                                      color: Color(0xff7589a2),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.right,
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
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            return RotatedBox(
                              quarterTurns: -1,
                              child: Text(
                                value.toStringAsFixed(0),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xff7589a2),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: barGroups,
                    gridData: FlGridData(show: true),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _handleExport('pdf'),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _handleExport('excel'),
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
