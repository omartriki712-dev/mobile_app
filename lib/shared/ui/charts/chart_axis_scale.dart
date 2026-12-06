import 'dart:math' as math;

/// Vertical axis range for a line chart: a "nice" rounded maximum value plus a
/// grid interval derived from it, so labels always read like `0`, `2k`, `4k`…
class ChartAxisScale {
  const ChartAxisScale({
    required this.maxValue,
    required this.interval,
  });

  /// Rounded top of the axis (always > 0).
  final double maxValue;

  /// Distance between two horizontal grid lines / labels.
  final double interval;

  /// Number of grid intervals between zero and [maxValue].
  int get tickCount => math.max(1, (maxValue / interval).round());

  /// Builds a scale that comfortably contains every value in [values].
  ///
  /// When there is no data at all (or every value is zero) the axis falls back
  /// to `0 – 100`, which keeps an empty chart readable.
  factory ChartAxisScale.forValues(Iterable<double> values, {int divisions = 5}) {
    final safeDivisions = divisions < 1 ? 1 : divisions;
    var peak = 0.0;
    for (final value in values) {
      if (value.isFinite && value > peak) peak = value;
    }

    if (peak <= 0) {
      return const ChartAxisScale(maxValue: 100, interval: 20);
    }

    final rawStep = peak / safeDivisions;
    final step = _niceStep(rawStep);
    final maxValue = (peak / step).ceil() * step;
    return ChartAxisScale(maxValue: maxValue, interval: step);
  }

  /// Rounds [raw] up to the closest `1`, `2`, `5`, `10`, … step.
  static double _niceStep(double raw) {
    if (raw <= 0 || !raw.isFinite) return 1;

    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final normalised = raw / magnitude;

    final double factor;
    if (normalised <= 1) {
      factor = 1;
    } else if (normalised <= 2) {
      factor = 2;
    } else if (normalised <= 5) {
      factor = 5;
    } else {
      factor = 10;
    }
    return factor * magnitude;
  }

  /// Formats an axis or tooltip number with a `k` / `M` suffix when needed.
  static String formatValue(double value) {
    final abs = value.abs();
    if (abs >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    if (abs >= 100) return value.toStringAsFixed(0);
    return value.toStringAsFixed(abs < 10 ? 2 : 1);
  }
}
