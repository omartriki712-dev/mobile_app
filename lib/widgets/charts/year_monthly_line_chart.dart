import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/widgets/charts/chart_axis_scale.dart';

const Color kSeriesTotal = Color(0xFF0866F5);
const Color kSeriesNet = Color(0xFF2F9E44);
const Color kSeriesVat = Color(0xFFE67700);

const Color _axisGrey = Color(0xFF62748A);
const Color _gridGrey = Color(0xFFE6E3DA);

const List<String> _monthLabels = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// A 12-point line chart comparing a year's totals month by month.
///
/// The x axis always lists the twelve months of [year]; the y axis is the
/// monetary value of the series. Three lines are drawn: total amount, net
/// amount and VAT.
class YearMonthlyLineChart extends StatefulWidget {
  const YearMonthlyLineChart({
    super.key,
    required this.year,
    required this.totalAmounts,
    required this.netAmounts,
    required this.vatAmounts,
    this.height = 280,
  }) : assert(totalAmounts.length == 12),
       assert(netAmounts.length == 12),
       assert(vatAmounts.length == 12);

  final int year;

  /// Twelve values, January first.
  final List<double> totalAmounts;
  final List<double> netAmounts;
  final List<double> vatAmounts;

  final double height;

  @override
  State<YearMonthlyLineChart> createState() => _YearMonthlyLineChartState();
}

class _YearMonthlyLineChartState extends State<YearMonthlyLineChart> {
  int? _touchedMonth;

  late final ChartAxisScale _scale = ChartAxisScale.forValues([
    ...widget.totalAmounts,
    ...widget.netAmounts,
    ...widget.vatAmounts,
  ]);

  LineChartBarData _buildLine(
    List<double> values,
    Color color, {
    bool dashed = false,
  }) {
    return LineChartBarData(
      spots: [
        for (var month = 0; month < values.length; month++)
          FlSpot(month.toDouble(), values[month]),
      ],
      isCurved: true,
      curveSmoothness: 0.25,
      preventCurveOverShooting: true,
      color: color,
      barWidth: 2.5,
      dashArray: dashed ? const [6, 4] : null,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final isTouched = index == _touchedMonth;
          return FlDotCirclePainter(
            radius: isTouched ? 5.5 : 3,
            color: color,
            strokeWidth: 2,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(show: false),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: _axisGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  List<LineTooltipItem> _tooltipItems(List<LineBarSpot> spots) {
    const labels = ['Total', 'Net amount', 'VAT'];
    final month = spots.first.spotIndex;
    final items = <LineTooltipItem>[
      LineTooltipItem(
        _monthNames[month],
        const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ];
    for (final spot in spots) {
      final label = labels[spot.barIndex];
      items.add(
        LineTooltipItem(
          '$label: ${ChartAxisScale.formatValue(spot.y)}',
          TextStyle(
            color: spot.bar.color ?? Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            _legendItem(kSeriesTotal, 'Total'),
            _legendItem(kSeriesNet, 'Net amount'),
            _legendItem(kSeriesVat, 'VAT'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: widget.height,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: 11,
              minY: 0,
              maxY: _scale.maxValue,
              clipData: const FlClipData.all(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: _scale.interval,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: _gridGrey, strokeWidth: 1),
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
                    reservedSize: 46,
                    interval: _scale.interval,
                    getTitlesWidget: (value, meta) {
                      if (value > _scale.maxValue + 0.001) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          ChartAxisScale.formatValue(value),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _axisGrey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final month = value.round();
                      if (month < 0 || month >= _monthLabels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _monthLabels[month],
                          style: const TextStyle(
                            fontSize: 10,
                            color: _axisGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchCallback: (event, response) {
                  final spots = response?.lineBarSpots;
                  final month = (spots == null || spots.isEmpty)
                      ? null
                      : spots.first.spotIndex;
                  if (month != _touchedMonth) {
                    setState(() => _touchedMonth = month);
                  }
                },
                getTouchedSpotIndicator: (barData, indexes) {
                  return indexes
                      .map(
                        (_) => TouchedSpotIndicatorData(
                          const FlLine(color: _gridGrey, strokeWidth: 1),
                          FlDotData(
                            getDotPainter: (spot, percent, barData, index) =>
                                FlDotCirclePainter(
                              radius: 5,
                              color: barData.color ?? _axisGrey,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            ),
                          ),
                        ),
                      )
                      .toList();
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF172B4D),
                  getTooltipItems: _tooltipItems,
                ),
              ),
              lineBarsData: [
                _buildLine(widget.totalAmounts, kSeriesTotal),
                _buildLine(widget.netAmounts, kSeriesNet),
                _buildLine(widget.vatAmounts, kSeriesVat, dashed: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
