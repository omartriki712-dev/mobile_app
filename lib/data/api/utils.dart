import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

export '../../managers/query_builder.dart';

const FlutterSecureStorage secureStorage = FlutterSecureStorage();

Future<Map<String, String>> getHeaders() async {
  final accessToken = await secureStorage.read(key: 'access');
  final Map<String, String> headers = {'Content-Type': 'application/json'};
  if (accessToken != null) {
    headers['Authorization'] = 'Bearer $accessToken';
  }
  return headers;
}

Future<void> clearToken() async {
  await Future.wait([
    secureStorage.delete(key: 'access'),
    secureStorage.delete(key: 'refresh'),
    secureStorage.delete(key: 'role'),
    secureStorage.delete(key: 'username'),
  ]);
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('access');
  await prefs.remove('user_id');
}
