import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/chart_and_list_skeleton.dart';

class SupplierStats extends StatefulWidget {
  final int selectedYear;
  final ValueChanged<int?>? onYearChanged;
  final List<int>? availableYears;
  final bool? isLoadingYears;

  const SupplierStats({
    super.key,
    required this.selectedYear,
    this.onYearChanged,
    this.availableYears,
    this.isLoadingYears,
  });

  @override
  State<SupplierStats> createState() => _SupplierStatsState();
}

class _SupplierStatsState extends State<SupplierStats> {
  bool _isLoading = true;
  List<CategoryOrSupplierExpense> _supplierExpenses = [];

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
      final suppliersActions = Provider.of<SuppliersActions>(
        context,
        listen: false,
      );
      final stats = await suppliersActions.getExpenseStatistics(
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

  Future<void> _pickYear() async {
    final availableYears = widget.availableYears;
    if (availableYears == null || availableYears.isEmpty) return;
    final year = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select year'),
        children: [
          for (final candidate in availableYears)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, candidate),
              child: Text(candidate.toString()),
            ),
        ],
      ),
    );
    if (year != null && widget.onYearChanged != null) {
      widget.onYearChanged!(year);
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
            .map((e) => e.totalAmount ?? 0)
            .fold(0.0, (max, current) => max > current ? max : current) *
        1.2;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Expenses by Supplier (${widget.selectedYear})',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                if (widget.availableYears != null && widget.availableYears!.isNotEmpty)
                  InkWell(
                    onTap: widget.isLoadingYears == true ? null : _pickYear,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4FF),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF0866F5).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 15, color: Color(0xFF0866F5)),
                          const SizedBox(width: 6),
                          Text(
                            widget.isLoadingYears == true ? 'Loading…' : widget.selectedYear.toString(),
                            style: const TextStyle(
                              color: Color(0xFF0866F5),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF0866F5), size: 20),
                        ],
                      ),
                    ),
                  ),
              ],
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
                          toY: _supplierExpenses[index].totalAmount ?? 0,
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
          ],
        ),
      ),
    );
  }
}
