const List<String> kMonthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// A full year of invoice statistics: the three annual totals plus their
/// month-by-month breakdown (index 0 = January).
class YearStatistics {
  const YearStatistics({
    required this.year,
    required this.totalAmount,
    required this.netAmount,
    required this.vatAmount,
    required this.monthlyTotal,
    required this.monthlyNet,
    required this.monthlyVat,
  });

  final int year;
  final double totalAmount;
  final double netAmount;
  final double vatAmount;

  /// Twelve values each, January first.
  final List<double> monthlyTotal;
  final List<double> monthlyNet;
  final List<double> monthlyVat;

  /// True when the year holds at least one invoice amount.
  bool get hasData =>
      monthlyTotal.any((value) => value != 0) ||
      monthlyNet.any((value) => value != 0) ||
      monthlyVat.any((value) => value != 0);

  /// Reads the map produced by `StatisticsActions.getGlobalStatistics`.
  factory YearStatistics.fromMap(Map<String, dynamic> map, {required int year}) {
    return YearStatistics(
      year: year,
      totalAmount: _toDouble(map['totalAmount']),
      netAmount: _toDouble(map['netAmount']),
      vatAmount: _toDouble(map['totalVat']),
      monthlyTotal: _monthlySeries(map['months']),
      monthlyNet: _monthlySeries(map['monthsNet']),
      monthlyVat: _monthlySeries(map['monthsVat']),
    );
  }

  /// An all-zero year, used while loading or after a failed request.
  factory YearStatistics.empty(int year) {
    return YearStatistics(
      year: year,
      totalAmount: 0,
      netAmount: 0,
      vatAmount: 0,
      monthlyTotal: List<double>.filled(12, 0),
      monthlyNet: List<double>.filled(12, 0),
      monthlyVat: List<double>.filled(12, 0),
    );
  }

  static double _toDouble(Object? value) =>
      value is num ? value.toDouble() : 0;

  static List<double> _monthlySeries(Object? raw) {
    if (raw is! Map) return List<double>.filled(12, 0);
    return [
      for (final month in kMonthNames) _toDouble(raw[month]),
    ];
  }
}
