import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService with ChangeNotifier {
  final String baseUrl;
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;

  AuthService({required this.baseUrl});

  /// Checks the supplied email and returns any signup details provided by the
  /// backend for the second signup step.
  Future<Map<String, dynamic>> signupStep1(String email) async {
    final url = Uri.parse('$baseUrl/signup/step1');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      dynamic decoded;
      try {
        decoded = response.body.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(response.body);
      } on FormatException {
        decoded = <String, dynamic>{};
      }
      final data = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
      if ((response.statusCode >= 200 && response.statusCode < 300) ||
          response.statusCode == 404) {
        return {'status': response.statusCode, 'data': data};
      }
      return {
        'status': response.statusCode,
        'message': data['message'] ?? 'Unable to check this email.',
      };
    } catch (_) {
      return {
        'status': 500,
        'message': 'Unable to reach the server. Try again.',
      };
    }
  }

  bool get isLoggedIn => _isLoggedIn;

  bool get isCheckingAuth => _isCheckingAuth;

  Future<void> loadInitialToken() async {
    _isCheckingAuth = true;
    notifyListeners();

    try {
      await _migrateLegacyAccessToken();
      _isLoggedIn = await checkAuthenticated();
    } catch (_) {
      _isLoggedIn = false;
    }

    _isCheckingAuth = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> signup(
    String firstname,
    String lastname,
    String username,
    String email,
    String password,
    String companyName,
    String phone,
  ) async {
    final url = Uri.parse('$baseUrl/signup/step2');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstname': firstname,
          'lastname': lastname,
          'user': {'username': username, 'email': email, 'password': password},
          'company': companyName,
          'phone': phone,
        }),
      );

      if (response.statusCode == 201) {
        return {'message': 'signup successful'};
      } else {
        final data = jsonDecode(response.body);
        return {'status': response.statusCode, 'message': data['message']};
      }
    } catch (e) {
      return {'message': 'API request failed', 'status': 500};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final decoded = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (decoded is! Map) {
        return {'message': 'Invalid login response.'};
      }
      final data = Map<String, dynamic>.from(decoded);
      await _saveToken(data);
      _isLoggedIn = true;
      notifyListeners();
      return {
        'message': 'login successful',
        'access': data['access'],
        'refresh': data['refresh'],
        'role': data['role'],
        'username': data['username'],
      };
    } else {
      final data = decoded is Map ? decoded : <String, dynamic>{};
      return {'status': response.statusCode, 'message': data['message']};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final url = Uri.parse('$baseUrl/logout');
      final refreshToken = await secureStorage.read(key: 'refresh');
      final response = await http.post(
        url,
        headers: await getHeaders(),
        body: jsonEncode({'refresh': refreshToken}),
      );
      return {
        'status': response.statusCode,
        'message': response.body.isEmpty ? '' : jsonDecode(response.body),
      };
    } finally {
      await clearToken();
      _isLoggedIn = false;
      notifyListeners();
    }
  }

  Future<void> _saveToken(Map<String, dynamic> token) async {
    final rawValues = <String, dynamic>{
      'access': token['access'],
      'refresh': token['refresh'],
      'role': token['role'],
      'username': token['username'],
    };
    final values = rawValues.map(
      (key, value) => MapEntry(key, value?.toString() ?? ''),
    );
    for (final entry in values.entries) {
      if (entry.value.isEmpty) {
        throw FormatException('Login response is missing ${entry.key}.');
      }
    }
    await Future.wait(
      values.entries.map(
        (entry) => secureStorage.write(key: entry.key, value: entry.value),
      ),
    );
  }

  Future<void> _migrateLegacyAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final legacyAccessToken = prefs.getString('access');
    if (await getToken() == null && legacyAccessToken != null) {
      await secureStorage.write(key: 'access', value: legacyAccessToken);
    }
    await prefs.remove('access');
    await prefs.remove('user_id');
  }

  Future<String?> getToken() async {
    return secureStorage.read(key: 'access');
  }

  Future<String?> getRole() async {
    return secureStorage.read(key: 'role');
  }

  Future<String?> getUsername() async {
    return secureStorage.read(key: 'username');
  }

  Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();
    if (token == null) {
      return {'status': 401, 'message': 'Unauthorized'};
    }

    final url = Uri.parse('$baseUrl/profile');
    final response = await http.get(url, headers: await getHeaders());

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final data = jsonDecode(response.body);
      return {'status': response.statusCode, 'message': data['message']};
    }
  }

  Future<bool> isConnected() async {
    final token = await getToken();
    return token != null;
  }

  Future<Map<String, dynamic>> sendOtp(String email) async {
    final url = Uri.parse('$baseUrl/otp/generate');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    if (response.statusCode == 200) {
      return {'message': 'otp sent', 'status': 200};
    } else {
      final data = jsonDecode(response.body);
      return {'message': data['message'], 'status': 400};
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final url = Uri.parse('$baseUrl/otp/verify');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    if (response.statusCode == 200) {
      return {'message': 'otp sent', 'status': 200};
    } else {
      final data = jsonDecode(response.body);
      return {'message': data['message'], 'status': 400};
    }
  }

  Future<bool> checkAuthenticated() async {
    if (await getToken() == null) return false;
    final url = Uri.parse('$baseUrl/verify_access');
    try {
      final response = await http.post(
        url,
        headers: await getHeaders(),
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map && data['valid'] == true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/profile');
    try {
      final response = await http.post(
        url,
        headers: await getHeaders(),
        body: jsonEncode(body),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {};
      }
    } catch (e) {
      return {};
    }
  }

  Future<Map<String, dynamic>> updatePassword(Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/update_password');
    final headers = {'Content-Type': 'application/json'};
    final authHeaders = await getHeaders();
    if (body['email'] == null && authHeaders['Authorization'] != null) {
      headers['Authorization'] = authHeaders['Authorization']!;
    }
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );
    final data = jsonDecode(response.body);
    data['status'] = response.statusCode;
    return data;
  }
}
