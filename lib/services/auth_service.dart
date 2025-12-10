import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_app/data/db/app_database.dart';
import 'package:mobile_app/data/db/daos/user_dao.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final String baseUrl;
  final UserDao userDao;

  AuthService({required this.baseUrl, required this.userDao});

  Future<Map<String, dynamic>> signup(
      String firstname, String lastname, String email, String password) async {
    // First, check if the user already exists in the local database
    final localUser = await userDao.getUserByEmail(email);
    if (localUser != null) {
      return {'status': 400, 'message': 'This email is already registered.'};
    }

    final connectivityResult = await (Connectivity().checkConnectivity());
    final isOnline = connectivityResult != ConnectivityResult.none;

    final newUser = UserTableCompanion.insert(
      firstname: firstname,
      lastname: lastname,
      email: email,
      password: password, // In a real app, hash the password
    );

    if (isOnline) {
      final url = Uri.parse('$baseUrl/jwt-auth/v1/signup');
      try {
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'firstname': firstname,
            'lastname': lastname,
            'email': email,
            'password': password,
          }),
        );

        if (response.statusCode == 201) {
          await userDao.saveUser(newUser);
          return {'message': 'signup successful'};
        } else {
          final data = jsonDecode(response.body);
          print('--------------------------');
          print(data);
          print('----------------------------');
          return {'status': response.statusCode, 'message': data['message']};
        }
      } catch (e) {
        print(e);
        await userDao.saveUser(newUser);
        return {'message': 'signup successful offline, API failed'};
      }
    } else {
      // Offline signup - local check is sufficient
      await userDao.saveUser(newUser);
      return {'message': 'signup successful offline'};
    }
  }

  // Login API
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/jwt-auth/v1/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _saveToken(data['access']);
      final user = await userDao.getUserByEmail(email);
      if (user != null) {
        // Set isConnected to true on successful login
        await userDao.updateUser(user.copyWith(isConnected: true));
      }
      return {'message': 'login successfull', 'access': data['access']};
    } else {
      final data = jsonDecode(response.body);
      return {'status': response.statusCode, 'message': data['message']};
    }
  }

  // Logout API
  Future<void> logout(String email) async {
    final user = await userDao.getUserByEmail(email);
    if (user != null) {
      await userDao.updateUser(user.copyWith(isConnected: false));
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }

  Future<bool> isConnected() async {
    final token = await getToken();
    return token != null;
  }
}
