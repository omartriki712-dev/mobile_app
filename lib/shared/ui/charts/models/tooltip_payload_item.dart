import 'package:material_ui/material_ui.dart';

class TooltipPayloadItem {
  final String? name;
  final String? dataKey;
  final num? value;
  final Color? color;
  final Color? fill;
  final bool hidden;

  const TooltipPayloadItem({
    this.name,
    this.dataKey,
    this.value,
    this.color,
    this.fill,
    this.hidden = false,
  });
}
