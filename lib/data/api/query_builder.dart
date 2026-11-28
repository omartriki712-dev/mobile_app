typedef FilterValue = Object;

String jsonToFilter(
  Map<String, dynamic>? filters, {
  String defaultOperator = 'eq',
}) {
  if (filters == null) return '';
  final pairs = <String>[];

  for (final entry in filters.entries) {
    final definition = entry.value;
    var type = _inferType(definition);
    var operator = defaultOperator;
    var value = definition;
    if (definition is Map && definition.containsKey('value')) {
      type = definition['type']?.toString() ?? type;
      operator = definition['operator']?.toString() ?? defaultOperator;
      value = definition['value'];
    }
    if (value == null) {
      throw ArgumentError('Invalid filter value for "${entry.key}".');
    }
    final formatter = _filterValue(entry.key, type, operator, value);
    pairs.addAll(formatter);
  }
  return pairs.join('&');
}

String buildAnnotations(Map<String, dynamic>? data) =>
    _buildNamedOperations('annotate', data ?? {});

String buildAggregations(Map<String, dynamic>? data) =>
    _buildNamedOperations('aggregate', data ?? {});

String _buildNamedOperations(String prefix, Map<String, dynamic> data) {
  final pairs = <String>[];
  for (final entry in data.entries) {
    final config = entry.value;
    if (config is! Map) continue;
    for (final operation in config.entries) {
      final value = operation.value;
      if (value is Map) {
        pairs.add(
          _buildNamedOperations(prefix, {
            '${entry.key}:${operation.key}': value,
          }),
        );
      } else {
        pairs.add(
          '${_encode('$prefix[${entry.key}:${operation.key}]')}=${_encode(value)}',
        );
      }
    }
  }
  return pairs.where((pair) => pair.isNotEmpty).join('&');
}

List<String> _filterValue(
  String attribute,
  String type,
  String operator,
  dynamic value,
) {
  String pair(String op, Object rawValue) =>
      '${_encode('filter[$attribute][$op]')}=${_encode(rawValue)}';

  switch (type) {
    case 'string':
      if (value is! String) {
        throw TypeError();
      }
      final stringOperators = {
        'eq': 'eq',
        'ne': 'ne',
        'contains': 'contains',
        'startsWith': 'startswith',
        'endsWith': 'endswith',
      };
      final mappedOperator = stringOperators[operator];
      if (mappedOperator == null) {
        throw ArgumentError('Unsupported string filter operator: $operator');
      }
      return [pair(mappedOperator, value)];
    case 'number':
    case 'float':
      if (value is! num) throw TypeError();
      if (operator == 'between') {
        final range = _numberRange(value);
        return [pair('between', '${range[0]},${range[1]}')];
      }
      if (!const ['eq', 'ne', 'gt', 'gte', 'lt', 'lte'].contains(operator)) {
        throw ArgumentError('Unsupported number filter operator: $operator');
      }
      return [pair(operator, value)];
    case 'boolean':
      if (value is! bool) throw TypeError();
      if (operator != 'eq') {
        throw ArgumentError('Unsupported boolean filter operator: $operator');
      }
      return [pair('eq', value ? 1 : 0)];
    case 'date':
      if (operator == 'between') {
        if (value is! List ||
            value.length != 2 ||
            value.any((item) => item is! String)) {
          throw TypeError();
        }
        return [
          pair('gte', value[0] as String),
          pair('lte', value[1] as String),
        ];
      }
      if (value is! String ||
          !const ['exact', 'gte', 'lte'].contains(operator)) {
        throw TypeError();
      }
      return [pair(operator, value)];
    case 'array':
      if (value is! List ||
          value.any(
            (item) => item is! String && item is! num && item is! bool,
          )) {
        throw TypeError();
      }
      if (operator != 'in' && operator != 'notIn') {
        throw ArgumentError('Unsupported array filter operator: $operator');
      }
      return [pair(operator == 'notIn' ? 'not_in' : 'in', value.join(','))];
    case 'object_select':
      if (value is! String && value is! num) throw TypeError();
      if (operator != 'exact') {
        throw ArgumentError('Unsupported object selector operator: $operator');
      }
      final selectedId = value is num ? value : num.tryParse(value);
      if (selectedId == null) {
        throw ArgumentError('Expected numeric object selector for $attribute.');
      }
      return [pair('exact', selectedId)];
    default:
      throw ArgumentError('Unsupported filter type: $type');
  }
}

String _inferType(dynamic value) {
  if (value is List) return 'array';
  if (value is String && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value)) {
    return 'date';
  }
  if (value is bool) return 'boolean';
  if (value is num) return 'number';
  if (value is String) return 'string';
  if (value is Map) return 'object_select';
  throw ArgumentError('Cannot infer filter type from $value.');
}

List<num> _numberRange(dynamic value) {
  if (value is! List ||
      value.length != 2 ||
      value.any((item) => item is! num)) {
    throw TypeError();
  }
  return [value[0] as num, value[1] as num];
}

String _encode(Object value) => Uri.encodeQueryComponent(value.toString());
