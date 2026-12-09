typedef FilterValue = Object;

const _typeDefaultOperators = {'array': 'in'};

String jsonToFilter(
  Map<String, dynamic>? filters, {
  String defaultOperator = 'eq',
}) {
  if (filters == null) return '';
  final pairs = <String>[];

  for (final entry in filters.entries) {
    final definition = entry.value;
    late final String type;
    late final String? explicitOperator;
    late final Object? value;
    if (definition is Map && definition.containsKey('value')) {
      final rawValue = definition['value'];
      final explicitType = definition['type'];
      type = explicitType is String ? explicitType : _inferType(rawValue);
      final rawOperator = definition['operator'];
      explicitOperator = rawOperator is String ? rawOperator : null;
      value = definition['value'];
    } else {
      type = _inferType(definition);
      explicitOperator = null;
      value = definition;
    }
    if (value == null) {
      throw ArgumentError('Invalid filter value for "${entry.key}".');
    }
    final operator =
        explicitOperator ?? _typeDefaultOperators[type] ?? defaultOperator;
    pairs.addAll(_filterValue(entry.key, type, operator, value));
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
  Object value,
) {
  String pair(String op, Object rawValue) =>
      'filter[${_encode(attribute)}][${_encode(op)}]=${_encode(rawValue)}';

  switch (type) {
    case 'string':
      if (value is! String) {
        throw ArgumentError.value(value, attribute, 'Expected a string.');
      }
      final stringOperators = {
        'eq': 'exact',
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
      if (operator == 'between') {
        final range = _numberRange(value, attribute);
        return [pair('between', '${range[0]},${range[1]}')];
      }
      if (value is! num) {
        throw ArgumentError.value(value, attribute, 'Expected a number.');
      }
      if (operator == 'exact') return [pair('exact', value)];
      if (!const ['eq', 'ne', 'gt', 'gte', 'lt', 'lte'].contains(operator)) {
        throw ArgumentError(
          'Unsupported number filter operator "$operator" for "$attribute".',
        );
      }
      return [pair(operator, value)];
    case 'boolean':
      if (value is! bool) {
        throw ArgumentError.value(value, attribute, 'Expected a boolean.');
      }
      if (operator != 'eq') {
        throw ArgumentError(
          'Unsupported boolean filter operator "$operator" for "$attribute".',
        );
      }
      return [pair('eq', value ? 1 : 0)];
    case 'date':
      if (operator == 'between') {
        if (value is! List ||
            value.length != 2 ||
            value.any((item) => item is! String)) {
          throw ArgumentError.value(
            value,
            attribute,
            'Expected a two-string date range.',
          );
        }
        return [
          pair('gte', value[0] as String),
          pair('lte', value[1] as String),
        ];
      }
      if (value is! String ||
          !const ['exact', 'gte', 'lte'].contains(operator)) {
        throw ArgumentError(
          'Unsupported date filter value or operator "$operator" '
          'for "$attribute".',
        );
      }
      return [pair(operator, value)];
    case 'array':
      if (value is! List ||
          value.any(
            (item) => item is! String && item is! num && item is! bool,
          )) {
        throw ArgumentError.value(
          value,
          attribute,
          'Expected an array of strings, numbers, or booleans.',
        );
      }
      if (operator != 'in' && operator != 'notIn') {
        throw ArgumentError(
          'Unsupported array filter operator "$operator" for "$attribute".',
        );
      }
      return [pair(operator == 'notIn' ? 'not_in' : 'in', value.join(','))];
    case 'object_select':
      if (value is! String && value is! num) {
        throw ArgumentError.value(
          value,
          attribute,
          'Expected a string or number object selector value.',
        );
      }
      if (operator != 'exact') {
        throw ArgumentError(
          'Unsupported object selector operator "$operator" for "$attribute".',
        );
      }
      final selectedId = value is num ? value : num.tryParse(value as String);
      if (selectedId == null) {
        throw ArgumentError('Expected numeric object selector for $attribute.');
      }
      return [pair('exact', selectedId)];
    default:
      throw ArgumentError(
        'No filter formatter registered for type "$type" '
        '(attribute "$attribute").',
      );
  }
}

String _inferType(Object? value) {
  if (value is List) return 'array';
  if (value is String && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value)) {
    return 'date';
  }
  if (value is bool) return 'boolean';
  if (value is num) return 'number';
  if (value is String) return 'string';
  throw ArgumentError('Cannot infer filter type from $value.');
}

List<num> _numberRange(Object value, String attribute) {
  if (value is! List ||
      value.length != 2 ||
      value.any((item) => item is! num)) {
    throw ArgumentError.value(value, attribute, 'Expected a two-number range.');
  }
  return [value[0] as num, value[1] as num];
}

String _encode(Object value) => Uri.encodeComponent(value.toString());
