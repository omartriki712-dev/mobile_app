import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config_item.dart';
import 'package:mobile_app/shared/ui/charts/models/tooltip_payload_item.dart';
import 'package:mobile_app/shared/ui/charts/models/tootltip_indicator.dart';
import 'package:mobile_app/shared/ui/charts/chart_provider.dart';

class ChartTooltipContent extends StatelessWidget {
  final bool active;
  final List<TooltipPayloadItem> payload;
  final String? label;
  final TooltipIndicator indicator;
  final bool hideLabel;
  final bool hideIndicator;
  final String? nameKey;
  final String? labelKey;
  final Color? color;
  final TextStyle? labelStyle;
  final Widget Function(String? label, List<TooltipPayloadItem> payload)?
  labelFormatter;
  final Widget Function(
    num value,
    String name,
    TooltipPayloadItem item,
    int index,
  )?
  formatter;

  const ChartTooltipContent({
    super.key,
    this.active = true,
    required this.payload,
    this.label,
    this.indicator = TooltipIndicator.dot,
    this.hideLabel = false,
    this.hideIndicator = false,
    this.nameKey,
    this.labelKey,
    this.color,
    this.labelStyle,
    this.labelFormatter,
    this.formatter,
  });

  Widget? _buildLabel(BuildContext context, ChartConfig config) {
    if (hideLabel || payload.isEmpty) return null;

    final item = payload.first;
    final key = labelKey ?? item.dataKey ?? item.name ?? 'value';
    final itemConfig = getPayloadConfig(config, item, key);
    final String? value = (labelKey == null && label != null)
        ? (config[label]?.label ?? label)
        : itemConfig?.label;

    final style = (labelStyle ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w500,
    );

    if (labelFormatter != null) {
      return DefaultTextStyle.merge(
        style: style,
        child: labelFormatter!(value, payload),
      );
    }
    if (value == null || value.isEmpty) return null;
    return Text(value, style: style);
  }

  @override
  Widget build(BuildContext context) {
    if (!active || payload.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final config = ChartScope.maybeOf(context) ?? const <String, ChartConfigItem>{};
    final nf = NumberFormat.decimalPattern();
    final nestLabel = payload.length == 1 && indicator != TooltipIndicator.dot;
    final tooltipLabel = _buildLabel(context, config);

    final items = payload.where((i) => !i.hidden).toList();

    return Container(
      constraints: const BoxConstraints(minWidth: 128),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.5),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodySmall!.copyWith(fontSize: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!nestLabel && tooltipLabel != null) ...[
              tooltipLabel,
              const SizedBox(height: 6),
            ],
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(height: 6),
              _buildItem(
                context,
                config,
                items[index],
                index,
                nf,
                nestLabel,
                tooltipLabel,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    ChartConfig config,
    TooltipPayloadItem item,
    int index,
    NumberFormat nf,
    bool nestLabel,
    Widget? tooltipLabel,
  ) {
    final theme = Theme.of(context);
    final key = nameKey ?? item.name ?? item.dataKey ?? 'value';
    final itemConfig = getPayloadConfig(config, item, key);
    final indicatorColor =
        color ?? item.fill ?? item.color ?? itemConfig?.color;

    if (formatter != null && item.value != null && item.name != null) {
      return formatter!(item.value!, item.name!, item, index);
    }

    final mutedColor = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    Widget? leading;
    if (itemConfig?.icon != null) {
      leading = Icon(itemConfig!.icon, size: 10, color: mutedColor);
    } else if (!hideIndicator) {
      leading = _buildIndicator(indicatorColor ?? Colors.grey, nestLabel);
    }

    final isDot = indicator == TooltipIndicator.dot;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: isDot
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.stretch,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 8)],
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: nestLabel
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (nestLabel && tooltipLabel != null) ...[
                      tooltipLabel,
                      const SizedBox(height: 6),
                    ],
                    Text(
                      itemConfig?.label ?? item.name ?? '',
                      style: TextStyle(color: mutedColor),
                    ),
                  ],
                ),
                if (item.value != null) ...[
                  const SizedBox(width: 16),
                  Text(
                    nf.format(item.value),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(Color c, bool nestLabel) {
    switch (indicator) {
      case TooltipIndicator.dot:
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: c,
            border: Border.all(color: c),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      case TooltipIndicator.line:
        return Container(
          width: 4,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      case TooltipIndicator.dashed:
        return Padding(
          padding: EdgeInsets.symmetric(vertical: nestLabel ? 2 : 0),
          child: CustomPaint(
            size: const Size(3, double.infinity),
            painter: _DashedLinePainter(c),
          ),
        );
    }
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dash = 3.0, gap = 3.0;
    final x = size.width / 2;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, (y + dash).clamp(0, size.height)),
        paint,
      );
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}
