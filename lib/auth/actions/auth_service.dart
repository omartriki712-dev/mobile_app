import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService with ChangeNotifier {
  final String baseUrl;
  final FlutterSecureStorage _storage;
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;

  AuthService({
    required this.baseUrl,
    FlutterSecureStorage storage = secureStorage,
  }) : _storage = storage;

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
      final userMap = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : const <String, dynamic>{};

      final accessToken =
          (data['access'] ?? data['access_token'] ?? data['token'])
              ?.toString()
              .trim() ??
          '';
      if (accessToken.isEmpty) {
        throw const FormatException('Login response is missing access token.');
      }
      final refreshToken =
          (data['refresh'] ?? data['refresh_token'])?.toString().trim() ?? '';

      var role = (data['role'] ?? userMap['role'])?.toString().trim() ?? '';
      var username =
          (data['username'] ?? userMap['username'])?.toString().trim() ?? '';

      // Store the access token first so getProfile() can authenticate if needed.
      await _storage.write(key: 'access', value: accessToken);
      if (role.isEmpty || username.isEmpty) {
        try {
          final profile = await getProfile();
          if (role.isEmpty) {
            role = profile['role']?.toString().trim() ?? '';
          }
          if (username.isEmpty) {
            username =
                (profile['username'] ?? profile['email'])?.toString().trim() ??
                '';
          }
        } catch (_) {
          // Fall back cleanly if profile fetch fails.
        }
      }
      if (username.isEmpty) {
        username = email.trim();
      }

      await saveSession(
        accessToken: accessToken,
        refreshToken: refreshToken.isEmpty ? null : refreshToken,
        role: role,
        username: username,
      );

      _isLoggedIn = true;
      notifyListeners();
      return {
        'message': 'login successful',
        'access': accessToken,
        if (refreshToken.isNotEmpty) 'refresh': refreshToken,
        'role': role,
        'username': username,
      };
    } else {
      final data = decoded is Map ? decoded : <String, dynamic>{};
      return {'status': response.statusCode, 'message': data['message']};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final url = Uri.parse('$baseUrl/logout');
      final refreshToken = await _storage.read(key: 'refresh');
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

  /// Persists the authenticated user's access token, role, and username in
  /// [FlutterSecureStorage].
  Future<void> saveSession({
    required String accessToken,
    required String role,
    required String username,
    String? refreshToken,
  }) async {
    final writes = <Future<void>>[
      _storage.write(key: 'access', value: accessToken),
      _storage.write(key: 'role', value: role),
      _storage.write(key: 'username', value: username),
      if (refreshToken != null && refreshToken.isNotEmpty)
        _storage.write(key: 'refresh', value: refreshToken),
    ];
    await Future.wait(writes);
  }

  Future<void> _migrateLegacyAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final legacyAccessToken = prefs.getString('access');
    if (await getToken() == null && legacyAccessToken != null) {
      await _storage.write(key: 'access', value: legacyAccessToken);
    }
    await prefs.remove('access');
    await prefs.remove('user_id');
  }

  Future<String?> getToken() async {
    return _storage.read(key: 'access');
  }

  Future<String?> getRole() async {
    return _storage.read(key: 'role');
  }

  Future<String?> getUsername() async {
    return _storage.read(key: 'username');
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
