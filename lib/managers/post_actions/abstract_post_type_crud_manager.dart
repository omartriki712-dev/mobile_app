import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/managers/utils.dart';

typedef EntityDecoder<T> = T Function(Map<String, dynamic> json);
typedef EntityEncoder<T> = Map<String, dynamic> Function(T entity);

class AbstractPostTypeCrudManager<T> {
  final ApiClient api;
  final String baseUrl;
  final String contentType;
  final Map<String, Map<String, dynamic>> fieldsMapper;
  final EntityDecoder<T> fromJson;
  final EntityEncoder<T> toJson;
  final Future<Map<String, String>> Function() headersProvider;

  AbstractPostTypeCrudManager({
    required this.api,
    required this.baseUrl,
    required this.contentType,
    required this.fieldsMapper,
    required this.fromJson,
    required this.toJson,
    this.headersProvider = getHeaders,
  }) : assert(contentType == 'formData' || contentType == 'application/json');

  Future<T> retrieve(int id) async {
    final response = await api.get(
      '$baseUrl/$id',
      headers: await headersProvider(),
    );
    return fromJson(_asJson(response, 'retrieve'));
  }

  Future<List<T>> list({
    Map<String, dynamic>? filter,
    Map<String, dynamic>? annotate,
  }) async {
    final query = _query(filter: filter, annotate: annotate);
    final response = await api.get(
      query.isEmpty ? baseUrl : '$baseUrl?$query',
      headers: await headersProvider(),
    );
    if (response is! Iterable) {
      throw const FormatException('Expected list endpoint to return a list.');
    }
    return response
        .map((item) => fromJson(_asJson(item, 'list item')))
        .toList();
  }

  Future<T> create(T entity) async {
    final response = await _send(baseUrl, entity);
    return fromJson(_asJson(response, 'create'));
  }

  Future<T> update(int id, T entity) async {
    final response = await _send('$baseUrl/$id', entity, method: 'PUT');
    return fromJson(_asJson(response, 'update'));
  }

  Future<void> delete(int id) async {
    await api.delete('$baseUrl/$id', headers: await headersProvider());
  }

  Future<dynamic> _send(
    String endpoint,
    T entity, {
    String method = 'POST',
  }) async {
    if (contentType == 'application/json') {
      final body = toJson(entity);
      if (method == 'PUT') {
        return api.put(endpoint, headers: await headersProvider(), body: body);
      }
      return api.post(endpoint, body, headers: await headersProvider());
    }
    return _sendFormData(endpoint, toJson(entity), method: method);
  }

  Future<dynamic> _sendFormData(
    String endpoint,
    Map<String, dynamic> data, {
    String method = 'POST',
  }) async {
    final request = http.MultipartRequest(
      method,
      Uri.parse('${api.baseUrl}$endpoint'),
    )..headers.addAll(await headersProvider());
    request.headers.remove('Content-Type');

    for (final entry in data.entries) {
      final fieldType = fieldsMapper[entry.key]?['type'];
      final value = entry.value;
      if (value == null) continue;
      if (fieldType == 'file') {
        if (value is http.MultipartFile) {
          request.files.add(value);
        } else if (value is File) {
          request.files.add(
            await http.MultipartFile.fromPath(entry.key, value.path),
          );
        } else if (value is String) {
          request.files.add(
            await http.MultipartFile.fromPath(entry.key, value),
          );
        } else {
          throw ArgumentError('Unsupported file value for ${entry.key}.');
        }
      } else if (fieldType == 'boolean') {
        request.fields[entry.key] = value == true ? '1' : '0';
      } else if (fieldType == 'string' || fieldType == 'number') {
        request.fields[entry.key] = value.toString();
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body.isNotEmpty ? response.body : 'Unknown error',
      );
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  String _query({
    Map<String, dynamic>? filter,
    Map<String, dynamic>? annotate,
  }) {
    return [
      jsonToFilter(filter),
      buildAnnotations(annotate),
    ].where((part) => part.isNotEmpty).join('&');
  }
}

Map<String, dynamic> _asJson(dynamic value, String operation) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Expected $operation endpoint to return an object.');
}
