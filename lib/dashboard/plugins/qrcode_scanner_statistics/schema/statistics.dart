import '../../../../schema/serializer_utils.dart';

class Statistics {
  final double? totalAmount;
  final double? netAmount;
  final double? vat;

  const Statistics({this.totalAmount, this.netAmount, this.vat});

  factory Statistics.fromJson(Map<String, dynamic> json) => Statistics(
    totalAmount: asDouble(jsonValue(json, 'total_amount', 'totalAmount')),
    netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')),
    vat: asDouble(json['vat']),
  );

  Map<String, dynamic> toJson() => {
    'total_amount': totalAmount,
    'net_amount': netAmount,
    'vat': vat,
  };
}

class CategoryOrSupplierExpense extends Statistics {
  final int id;
  final String name;

  const CategoryOrSupplierExpense({
    required this.id,
    required this.name,
    super.totalAmount,
    super.netAmount,
    super.vat,
  });

  factory CategoryOrSupplierExpense.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    if (id == null) {
      throw const FormatException(
        'Expected supplier/category id to be an integer.',
      );
    }
    return CategoryOrSupplierExpense(
      id: id,
      name: json['name']?.toString() ?? '',
      totalAmount: asDouble(jsonValue(json, 'total_amount', 'totalAmount')),
      netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')),
      vat: asDouble(json['vat']),
    );
  }

  @override
  Map<String, dynamic> toJson() => {'id': id, 'name': name, ...super.toJson()};
}

class PerYear extends Statistics {
  final int dateYear;

  const PerYear({
    required this.dateYear,
    super.totalAmount,
    super.netAmount,
    super.vat,
  });

  factory PerYear.fromJson(Map<String, dynamic> json) {
    final year = asInt(json['date__year']);
    if (year == null) {
      throw const FormatException('Expected date__year to be an integer.');
    }
    return PerYear(
      dateYear: year,
      totalAmount: asDouble(jsonValue(json, 'total_amount', 'totalAmount')),
      netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')),
      vat: asDouble(json['vat']),
    );
  }

  @override
  Map<String, dynamic> toJson() => {'date__year': dateYear, ...super.toJson()};
}

class PerMonth extends Statistics {
  final String dateMonth;

  const PerMonth({
    required this.dateMonth,
    super.totalAmount,
    super.netAmount,
    super.vat,
  });

  factory PerMonth.fromJson(Map<String, dynamic> json) => PerMonth(
    dateMonth: json['date__month']?.toString() ?? '',
    totalAmount: asDouble(jsonValue(json, 'total_amount', 'totalAmount')),
    netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')),
    vat: asDouble(json['vat']),
  );

  @override
  Map<String, dynamic> toJson() => {
    'date__month': dateMonth,
    ...super.toJson(),
  };
}
