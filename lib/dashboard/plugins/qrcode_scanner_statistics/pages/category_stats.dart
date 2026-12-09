import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/chart_and_list_skeleton.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart'
    show CategoryOrSupplierExpense;
import 'package:provider/provider.dart';

class CategoryStats extends StatefulWidget {
  final int selectedYear;
  final ValueChanged<int?>? onYearChanged;
  final List<int>? availableYears;
  final bool? isLoadingYears;

  const CategoryStats({
    super.key,
    required this.selectedYear,
    this.onYearChanged,
    this.availableYears,
    this.isLoadingYears,
  });

  @override
  State<CategoryStats> createState() => _CategoryStats();
}

class _CategoryStats extends State<CategoryStats> {
  List<CategoryOrSupplierExpense> categoryExpenses = [];
  late CategoriesActions _categoriesActions;
  bool _isLoading = true;
  late double totalAmount;
  late double maxY;

  @override
  void initState() {
    super.initState();
    _categoriesActions = Provider.of<CategoriesActions>(context, listen: false);
    _fetchStats();
  }

  @override
  void didUpdateWidget(covariant CategoryStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear) _fetchStats();
  }

  Future<void> _fetchStats() async {
    setState(() => _isLoading = true);
    try {
      final data = await _categoriesActions.getExpenseStatistics(
        params: {'year': widget.selectedYear},
      );
      if (!mounted) return;
      setState(() {
        categoryExpenses = data;
        totalAmount = data.fold(
          0,
          (sum, item) => sum + (item.totalAmount ?? 0),
        );
        maxY =
            data
                .map((item) => item.totalAmount ?? 0)
                .fold(0.0, (max, value) => max > value ? max : value) *
            1.2;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Error fetching category stats: $error');
      if (mounted) setState(() => _isLoading = false);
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
    return _isLoading
        ? ChartAndListSkeleton()
        : Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Expenses by Category (${widget.selectedYear})',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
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
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                    final category =
                                        categoryExpenses[groupIndex];
                                    return BarTooltipItem(
                                      '${category.name}\n',
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text:
                                              '\$${rod.toY.toStringAsFixed(2)}',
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
                                getTitlesWidget:
                                    (double value, TitleMeta meta) {
                                      final index = value.toInt();
                                      if (index >= 0 &&
                                          index < categoryExpenses.length) {
                                        return Text(
                                          categoryExpenses[index].name,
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
                            categoryExpenses.length,
                            (index) => BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: categoryExpenses[index].totalAmount ?? 0,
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
                    Text(
                      'Expense Details',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categoryExpenses.length,
                      itemBuilder: (context, index) {
                        final item = categoryExpenses[index];
                        final percentage =
                            ((item.totalAmount ?? 0) /
                                (totalAmount == 0 ? 100 : totalAmount)) *
                            100;
                        return Card(
                          elevation: 1,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.category,
                                  color: Theme.of(context).primaryColor,
                                  size: 30,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: LinearProgressIndicator(
                                                value:
                                                    (item.totalAmount ?? 0) /
                                                    (maxY == 0 ? 100 : maxY),
                                                // MaxY is 20
                                                minHeight: 10,
                                                backgroundColor: Theme.of(
                                                  context,
                                                ).primaryColor.withAlpha(51),
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(
                                                      Theme.of(
                                                        context,
                                                      ).primaryColor,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${percentage.toStringAsFixed(0)}%',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  '\$${(item.totalAmount ?? 0).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.grey[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
