import 'package:mobile_app/shared/ui/charts/models/chart_config.dart';
import 'package:mobile_app/shared/ui/charts/models/chart_config_item.dart';
import 'package:mobile_app/shared/ui/charts/models/tooltip_payload_item.dart';

extension ChartConfigLookup on ChartConfig {
  /// Equivalent of getPayloadConfigFromPayload.
  ChartConfigItem? resolve(TooltipPayloadItem item, String key) =>
      this[key] ?? this[item.dataKey] ?? this[item.name];
}
