import 'package:material_ui/material_ui.dart';

enum ChartKind { line, bar, pie, scatter, radar, candlestick, gauge }

class ChartCatalogEntry {
  const ChartCatalogEntry({
    required this.kind,
    required this.title,
    required this.description,
    required this.sampleCount,
    required this.icon,
  });

  final ChartKind kind;
  final String title;
  final String description;
  final int sampleCount;
  final IconData icon;

  static const all = <ChartCatalogEntry>[
    ChartCatalogEntry(
      kind: ChartKind.line,
      title: 'Line charts',
      description: 'Track trends and changes across ordered time periods.',
      sampleCount: 13,
      icon: Icons.show_chart_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.bar,
      title: 'Bar charts',
      description: 'Compare values across categories or grouped series.',
      sampleCount: 8,
      icon: Icons.bar_chart_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.pie,
      title: 'Pie charts',
      description: 'Show how individual categories contribute to a whole.',
      sampleCount: 4,
      icon: Icons.pie_chart_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.scatter,
      title: 'Scatter charts',
      description: 'Explore relationships between two numeric variables.',
      sampleCount: 2,
      icon: Icons.scatter_plot_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.radar,
      title: 'Radar charts',
      description: 'Compare multiple measures across shared dimensions.',
      sampleCount: 1,
      icon: Icons.radar_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.candlestick,
      title: 'Candlestick charts',
      description: 'Visualize open, high, low and close values per period.',
      sampleCount: 1,
      icon: Icons.candlestick_chart_rounded,
    ),
    ChartCatalogEntry(
      kind: ChartKind.gauge,
      title: 'Gauge charts',
      description: 'Present a single value against a target or range.',
      sampleCount: 4,
      icon: Icons.speed_rounded,
    ),
  ];
}
