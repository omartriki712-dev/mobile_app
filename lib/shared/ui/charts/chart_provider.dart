import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config_item.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config_lookup.dart';
import 'package:mobile_app/shared/ui/charts/models/tooltip_payload_item.dart';

class ChartScope extends InheritedWidget {
  const ChartScope({super.key, required this.config, required super.child});

  final ChartConfig config;

  static ChartConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChartScope>()?.config;

  static ChartConfig of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChartScope>();
    assert(
      scope != null,
      'ChartScope.of() called with a context that does not contain a ChartScope.',
    );
    return scope!.config;
  }

  @override
  bool updateShouldNotify(ChartScope oldWidget) =>
      !mapEquals(config, oldWidget.config);
}

class ChartProvider extends StatelessWidget {
  const ChartProvider({super.key, required this.config, required this.child});

  final ChartConfig config;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ChartScope(config: config, child: child);
}

ChartConfigItem? getPayloadConfig(
  ChartConfig config,
  TooltipPayloadItem item,
  String key,
) => config.resolve(item, key);
