import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_app/data/api/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService with ChangeNotifier {
  final String baseUrl;
  bool _isLoggedIn = false;
  bool _isCheckingAuth = true;

  AuthService({required this.baseUrl});

  bool get isLoggedIn => _isLoggedIn;

  bool get isCheckingAuth => _isCheckingAuth;

  Future<void> loadInitialToken() async {
    _isCheckingAuth = true;
    notifyListeners();

    _isLoggedIn = await checkAuthenticated();

    _isCheckingAuth = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> signup(
    String firstname,
    String lastname,
    String email,
    String password,
    String companyName,
  ) async {
    final url = Uri.parse('$baseUrl/signup');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstname': firstname,
          'lastname': lastname,
          'email': email,
          'password': password,
          'companyName': companyName,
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

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      await _saveToken(data);
      _isLoggedIn = true;
      notifyListeners();
      return {'message': 'login successful', 'access': data['access']};
    } else {
      return {'status': response.statusCode, 'message': data['message']};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    final url = Uri.parse('$baseUrl/logout');
    final response = await http.post(
      url,
      headers: await getHeaders(),
      body: jsonEncode({}),
    );
    await clearToken(); // From utils.dart
    _isLoggedIn = false;
    notifyListeners();
    return {
      'status': response.statusCode,
      'message': jsonDecode(response.body),
    };
  }

  Future<void> _saveToken(Map<String, dynamic> token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access', token['access']);
    await prefs.setInt('user_id', token['user_id']);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access');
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
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    final accessToken = prefs.getString('access');

    if (userId == null || accessToken == null) {
      return false;
    }

    final url = Uri.parse('$baseUrl/check_authenticated');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'access': accessToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['authenticated'] == true;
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
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('access');
    final headers = {'Content-Type': 'application/json'};
    if (accessToken != null && body['email'] == null) {
      headers['Authorization'] = 'Bearer $accessToken';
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
