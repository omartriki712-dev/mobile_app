import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, String>> getHeaders() async {
  final prefs = await SharedPreferences.getInstance();
  final accessToken = prefs.getString('access');
  final Map<String, String> headers = {'Content-Type': 'application/json'};
  if (accessToken != null) {
    headers['Authorization'] = 'Bearer $accessToken';
  }
  return headers;
}

Future<void> clearToken() async {
  final prefs = await SharedPreferences.getInstance();
  prefs.remove('access');
  prefs.remove('user_id');
}
