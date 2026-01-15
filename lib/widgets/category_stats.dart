import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_app/services/category_service.dart';
import 'package:mobile_app/schema/category.dart';
import 'package:mobile_app/widgets/skeletons/chart_and_list_skeleton.dart';
import 'package:provider/provider.dart';

class CategoryStats extends StatefulWidget {
  final int selectedYear;

  const CategoryStats({super.key, required this.selectedYear});

  @override
  State<CategoryStats> createState() => _CategoryStats();
}

class _CategoryStats extends State<CategoryStats> {
  late List<Category> categoryExpenses;
  late CategoryService? _categoryService;
  bool _isLoading = true;
  late double totalAmount;
  late double maxY;

  _CategoryStats();

  @override
  @override
  void initState() {
    super.initState();
    setState(() {
      _isLoading = true;
    });
    _categoryService = Provider.of<CategoryService>(context, listen: false);
    if (mounted) {
      _categoryService!
          .getCategories(params: {'year': widget.selectedYear})
          .then((data) {
        setState(() {
          _isLoading = false;
          categoryExpenses = data;
          totalAmount = categoryExpenses.fold(
            0,
                (sum, item) => sum + item.totalAmount!,
          );
          maxY = categoryExpenses
              .map((e) => e.totalAmount as double)
              .fold(
            0.0,
                (max, current) => max > current ? max : current,
          ) *
              1.2;
        });
      });
    }
  }

  @override
  void didUpdateWidget(covariant CategoryStats oldWidget) {
    super.didUpdateWidget(oldWidget);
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
              Text(
                'Total Expenses by Category (${widget.selectedYear})',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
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
                        getTooltipItem:
                            (group, groupIndex, rod, rodIndex) {
                          final category = categoryExpenses[groupIndex];
                          return BarTooltipItem(
                            '${category.name}\n',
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
                            toY: categoryExpenses[index].totalAmount!,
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
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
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
                  final percentage = (item.totalAmount! /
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                          value: item.totalAmount! /
                                              (maxY == 0 ? 100 : maxY),
                                          // MaxY is 20
                                          minHeight: 10,
                                          backgroundColor: Theme.of(
                                            context,
                                          ).primaryColor.withAlpha(51),
                                          valueColor:
                                          AlwaysStoppedAnimation<
                                              Color>(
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
                            '\$${item.totalAmount!.toStringAsFixed(2)}',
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
