import 'dart:io';

const _mobileKeys = [
  'BACKEND_AUTH_URL',
  'BACKEND_HR_URL',
  'BACKEND_QRCODE_SCANNER_URL',
];

Future<void> main() async {
  final source = File('.env');
  if (!await source.exists()) {
    throw StateError('Missing .env in the project root.');
  }

  final values = _parseEnv(await source.readAsLines());
  final output = StringBuffer();

  for (final key in _mobileKeys) {
    final value = _resolve(key, values, <String>{}).trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw FormatException('$key must resolve to an absolute HTTP(S) URL.');
    }
    output.writeln('$key=${value.replaceFirst(RegExp(r'/+$'), '')}');
  }

  final destination = File('assets/.env.mobile');
  await destination.parent.create(recursive: true);
  await destination.writeAsString(output.toString());
  stdout.writeln(
    'Generated assets/.env.mobile with ${_mobileKeys.length} endpoint settings.',
  );
}

Map<String, String> _parseEnv(List<String> lines) {
  final values = <String, String>{};
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

    final assignment = trimmed.startsWith('export ')
        ? trimmed.substring('export '.length)
        : trimmed;
    final separator = assignment.indexOf('=');
    if (separator < 1) continue;

    final key = assignment.substring(0, separator).trim();
    var value = assignment.substring(separator + 1).trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    values[key] = value;
  }
  return values;
}

String _resolve(String key, Map<String, String> values, Set<String> resolving) {
  final rawValue = values[key];
  if (rawValue == null) {
    throw FormatException('Missing $key in .env.');
  }
  if (!resolving.add(key)) {
    throw FormatException('Circular .env variable reference involving $key.');
  }

  final referencePattern = RegExp(
    r'\$\{([A-Za-z_][A-Za-z0-9_]*)\}|\$([A-Za-z_][A-Za-z0-9_]*)',
  );
  final resolved = rawValue.replaceAllMapped(referencePattern, (match) {
    final reference = match.group(1) ?? match.group(2)!;
    return _resolve(reference, values, resolving);
  });
  resolving.remove(key);
  return resolved;
}
