import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile_app/widgets/api_ui.dart';

class ApiClient {
  final String baseUrl;
  final Map<String, String>? defaultHeaders;

  ApiClient({required this.baseUrl, this.defaultHeaders});

  // -------------------------------------------------------------
  // Generic GET request
  // -------------------------------------------------------------
  dynamic get(String endpoint, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        ...?defaultHeaders,
        ...?headers,
      },
    );

    return _handleResponse(response);
  }

  // -------------------------------------------------------------
  // Generic POST request
  // -------------------------------------------------------------
  dynamic post(
      String endpoint,
      Map<String, dynamic> json, {
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        ...?defaultHeaders,
        ...?headers,
      },
      body: jsonEncode(json),
    );

    return _handleResponse(response)!;
  }

  // -------------------------------------------------------------
  // Generic PUT request
  // -------------------------------------------------------------
  dynamic put(
      String endpoint, {
        Map<String, String>? headers,
        dynamic body,
      }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        ...?defaultHeaders,
        ...?headers,
      },
      body: jsonEncode(body),
    );

    return _handleResponse(response)!;
  }

  // -------------------------------------------------------------
  // Generic DELETE request
  // -------------------------------------------------------------
  Future<dynamic> delete(
      String endpoint, {
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse('$baseUrl$endpoint');

    final response = await http.delete(
      uri,
      headers: {
        'Content-Type': 'application/json',
        ...?defaultHeaders,
        ...?headers,
      },
    );

    return _handleResponse(response);
  }

  // -------------------------------------------------------------
  // Handle responses
  // -------------------------------------------------------------
  dynamic _handleResponse(http.Response response) async {
    final status = response.statusCode;
    if (response.statusCode == 403) {
      ApiUI.redirectToLogin();
    }
    if (status >= 200 && status < 300) {
      if (response.body.isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } catch (e) {
        return {
          'message': jsonDecode(response.body)['message'],
          'status': response.statusCode,
        };
      }
    } else {
      throw ApiException(
        statusCode: status,
        message: response.body.isNotEmpty ? response.body : "Unknown error",
      );
    }
  }
}

// ===================================================================
// Custom exception class
// ===================================================================
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => "ApiException(status: $statusCode, message: $message)";
}
