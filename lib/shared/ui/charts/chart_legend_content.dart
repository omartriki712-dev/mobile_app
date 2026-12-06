import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config_item.dart';

class ChartLegendContent extends StatelessWidget {
  const ChartLegendContent({
    super.key,
    required this.config,
    this.vertical = false,
    this.spacing = 16,
    this.runSpacing = 8,
  });

  final ChartConfig config;
  final bool vertical;
  final double spacing;
  final double runSpacing;

  Widget _item(BuildContext context, String key, ChartConfigItem item) {
    final color = item.color ?? Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.icon case final icon?)
          Icon(icon, size: 14, color: color)
        else
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 6),
        Text(item.label ?? key, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = config.entries.toList(growable: false);
    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0) SizedBox(height: runSpacing),
            _item(context, entries[index].key, entries[index].value),
          ],
        ],
      );
    }

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: [
        for (final entry in entries) _item(context, entry.key, entry.value),
      ],
    );
  }
}
