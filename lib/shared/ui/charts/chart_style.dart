import 'package:material_ui/material_ui.dart';

@immutable
class ChartStyle {
  const ChartStyle({
    this.axisColor = const Color(0xFF62748A),
    this.gridColor = const Color(0xFFE6E3DA),
    this.tooltipColor = const Color(0xFF172B4D),
    this.seriesColors = const [
      Color(0xFF0866F5),
      Color(0xFF2F9E44),
      Color(0xFFE67700),
      Color(0xFF7048E8),
      Color(0xFFD6336C),
    ],
  });

  final Color axisColor;
  final Color gridColor;
  final Color tooltipColor;
  final List<Color> seriesColors;
}
