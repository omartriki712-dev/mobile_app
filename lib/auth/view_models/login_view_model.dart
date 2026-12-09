import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/managers/utils.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing sign-in form controllers, visibility, and auth login.
class LoginViewModel extends BaseViewModel {
  LoginViewModel({
    required AuthService authService,
    FlutterSecureStorage? storage,
  }) : _authService = authService,
       _storage = storage ?? secureStorage;

  final AuthService _authService;
  final FlutterSecureStorage _storage;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  String? get errorMessage => _errorMessage;

  void togglePasswordVisibility() {
    if (_isLoading) return;
    _isPasswordVisible = !_isPasswordVisible;
    notifyStateChanged();
  }

  /// Validates inputs and logs in. Returns `true` on authenticated success.
  Future<bool> login() async {
    if (_isLoading || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyStateChanged();

    try {
      final result = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (result['access'] != null) {
        final accessToken = result['access'].toString();
        final role = result['role']?.toString() ?? '';
        final username =
            result['username']?.toString() ?? emailController.text.trim();
        final refreshToken = result['refresh']?.toString();

        await Future.wait([
          _storage.write(key: 'access', value: accessToken),
          _storage.write(key: 'role', value: role),
          _storage.write(key: 'username', value: username),
          if (refreshToken != null && refreshToken.isNotEmpty)
            _storage.write(key: 'refresh', value: refreshToken),
        ]);
        return true;
      }

      _errorMessage = result['message']?.toString() ?? 'An unknown error occurred.';
      return false;
    } on FormatException catch (e) {
      _errorMessage = e.message;
      return false;
    } on Exception {
      _errorMessage =
          'Unable to sign in right now. Check your connection and try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
