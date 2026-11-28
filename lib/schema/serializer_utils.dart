int? asInt(dynamic value) =>
    value == null ? null : int.tryParse(value.toString());

double? asDouble(dynamic value) =>
    value == null ? null : double.tryParse(value.toString());

DateTime? asDateTime(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

dynamic jsonValue(
  Map<String, dynamic> json,
  String snakeCase,
  String camelCase,
) => json[snakeCase] ?? json[camelCase];
