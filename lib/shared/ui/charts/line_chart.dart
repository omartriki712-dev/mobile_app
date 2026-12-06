import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/chart_axis_scale.dart';

const Color _axisGrey = Color(0xFF62748A);
const Color _gridGrey = Color(0xFFE6E3DA);
const Color _tooltipBackground = Color(0xFF172B4D);

class LineChartSeries {
  const LineChartSeries({
    required this.label,
    required this.values,
    required this.color,
    this.dashed = false,
  });

  final String label;
  final List<double> values;
  final Color color;
  final bool dashed;
}

class GenericLineChart extends StatefulWidget {
  const GenericLineChart({
    super.key,
    required this.xAxisLabels,
    required this.series,
    this.tooltipXLabels,
    this.height = 280,
    this.formatValue = ChartAxisScale.formatValue,
    this.showLegend = true,
  });

  final List<String> xAxisLabels;
  final List<String>? tooltipXLabels;
  final List<LineChartSeries> series;
  final double height;
  final String Function(double) formatValue;
  final bool showLegend;

  @override
  State<GenericLineChart> createState() => _GenericLineChartState();
}

class _GenericLineChartState extends State<GenericLineChart> {
  int? _touchedIndex;

  LineChartBarData _buildLine(LineChartSeries series, int touchedIndex) {
    return LineChartBarData(
      spots: [
        for (var index = 0; index < series.values.length; index++)
          FlSpot(index.toDouble(), series.values[index]),
      ],
      isCurved: true,
      curveSmoothness: 0.25,
      preventCurveOverShooting: true,
      color: series.color,
      barWidth: 2.5,
      dashArray: series.dashed ? const [6, 4] : null,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final isTouched = index == touchedIndex;
          return FlDotCirclePainter(
            radius: isTouched ? 5.5 : 3,
            color: series.color,
            strokeWidth: 2,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(show: false),
    );
  }

  Widget _legendItem(LineChartSeries series) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: series.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          series.label,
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
    final index = spots.first.spotIndex;
    final tooltipLabels = widget.tooltipXLabels ?? widget.xAxisLabels;
    final items = <LineTooltipItem>[
      LineTooltipItem(
        tooltipLabels[index],
        const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ];

    for (final spot in spots) {
      final series = widget.series[spot.barIndex];
      items.add(
        LineTooltipItem(
          '${series.label}: ${widget.formatValue(spot.y)}',
          TextStyle(
            color: series.color,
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
    if (widget.xAxisLabels.isEmpty ||
        widget.series.isEmpty ||
        widget.series.any(
          (series) => series.values.length != widget.xAxisLabels.length,
        ) ||
        (widget.tooltipXLabels != null &&
            widget.tooltipXLabels!.length != widget.xAxisLabels.length)) {
      throw ArgumentError(
        'Each line series and tooltip labels must match xAxisLabels.',
      );
    }

    final scale = ChartAxisScale.forValues(
      widget.series.expand((series) => series.values),
    );
    final maxX = widget.xAxisLabels.length == 1
        ? 1.0
        : (widget.xAxisLabels.length - 1).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showLegend) ...[
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: widget.series.map(_legendItem).toList(),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          height: widget.height,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: maxX,
              minY: 0,
              maxY: scale.maxValue,
              clipData: const FlClipData.all(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: scale.interval,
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
                    interval: scale.interval,
                    getTitlesWidget: (value, meta) {
                      if (value > scale.maxValue + 0.001) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          widget.formatValue(value),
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
                      final index = value.round();
                      if (index < 0 || index >= widget.xAxisLabels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          widget.xAxisLabels[index],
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
                  final index = (spots == null || spots.isEmpty)
                      ? null
                      : spots.first.spotIndex;
                  if (index != _touchedIndex) {
                    setState(() => _touchedIndex = index);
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
                  getTooltipColor: (_) => _tooltipBackground,
                  getTooltipItems: _tooltipItems,
                ),
              ),
              lineBarsData: [
                for (final series in widget.series)
                  _buildLine(series, _touchedIndex ?? -1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
