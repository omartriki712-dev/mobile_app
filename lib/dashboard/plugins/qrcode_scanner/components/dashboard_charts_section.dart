import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/chart_axis_scale.dart';

const Color _overviewBlue = Color(0xFF0866F5);
const Color _overviewInk = Color(0xFF172B4D);
const Color _overviewMuted = Color(0xFF62748A);
const Color _overviewBorder = Color(0xFFE8EDF2);

class DashboardChartsSection extends StatelessWidget {
  const DashboardChartsSection({
    super.key,
    required this.isSideBySide,
    required this.days,
    required this.dailyExpenses,
    required this.dailyVolumes,
    required this.formatExpenseAxisValue,
    required this.formatExpenseTooltipValue,
  });

  final bool isSideBySide;
  final List<DateTime> days;
  final List<double> dailyExpenses;
  final List<double> dailyVolumes;
  final String Function(double) formatExpenseAxisValue;
  final String Function(double) formatExpenseTooltipValue;

  @override
  Widget build(BuildContext context) {
    final expensesCard = _Last7DaysChartCard(
      title: 'Expenses · last 7 days',
      days: days,
      values: dailyExpenses,
      defaultMaxY: 4,
      defaultInterval: 1,
      formatAxisValue: formatExpenseAxisValue,
      formatTooltipValue: formatExpenseTooltipValue,
    );

    final volumeCard = _Last7DaysChartCard(
      title: 'Invoice volume · last 7 days',
      days: days,
      values: dailyVolumes,
      defaultMaxY: 4,
      defaultInterval: 1,
      integerOnly: true,
      formatAxisValue: (value) => value.round().toString(),
      formatTooltipValue: (value) {
        final count = value.round();
        return '$count ${count == 1 ? 'invoice' : 'invoices'}';
      },
    );

    if (isSideBySide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: expensesCard),
          const SizedBox(width: 16),
          Expanded(child: volumeCard),
        ],
      );
    }

    return Column(
      children: [expensesCard, const SizedBox(height: 16), volumeCard],
    );
  }
}

class _Last7DaysChartCard extends StatelessWidget {
  const _Last7DaysChartCard({
    required this.title,
    required this.days,
    required this.values,
    required this.defaultMaxY,
    required this.defaultInterval,
    required this.formatAxisValue,
    required this.formatTooltipValue,
    this.integerOnly = false,
  }) : assert(days.length == 7 && values.length == 7);

  final String title;
  final List<DateTime> days;
  final List<double> values;
  final double defaultMaxY;
  final double defaultInterval;
  final String Function(double) formatAxisValue;
  final String Function(double) formatTooltipValue;
  final bool integerOnly;

  @override
  Widget build(BuildContext context) {
    final peak = values.fold<double>(0.0, math.max);
    final double maxY;
    final double interval;

    if (peak <= 0) {
      maxY = defaultMaxY;
      interval = defaultInterval;
    } else if (integerOnly) {
      final scale = ChartAxisScale.forValues(values, divisions: 4);
      interval = math.max(1, scale.interval.ceilToDouble());
      maxY = math.max(defaultMaxY, (peak / interval).ceil() * interval);
    } else {
      final scale = ChartAxisScale.forValues(values, divisions: 4);
      maxY = scale.maxValue;
      interval = scale.interval;
    }

    final dateFmt = DateFormat('MMM d');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 22, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _overviewBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _overviewInk,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxY,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: Color(0xFFF0F3F7), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 54,
                      interval: interval,
                      getTitlesWidget: (value, meta) {
                        if (value > maxY + 0.001) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            formatAxisValue(value),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 11,
                              color: _overviewMuted,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= days.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            dateFmt.format(days[index]),
                            style: const TextStyle(
                              fontSize: 11,
                              color: _overviewMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => _overviewInk,
                    getTooltipItems: (spots) => spots.map((spot) {
                      final dayIndex = spot.spotIndex.clamp(0, days.length - 1);
                      return LineTooltipItem(
                        '${dateFmt.format(days[dayIndex])}\n${formatTooltipValue(spot.y)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < values.length; i++)
                        FlSpot(i.toDouble(), values[i]),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.25,
                    preventCurveOverShooting: true,
                    color: _overviewBlue,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: peak > 0,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 3.5,
                            color: _overviewBlue,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: peak > 0,
                      color: _overviewBlue.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
