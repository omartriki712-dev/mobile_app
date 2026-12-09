import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing the reset-password OTP request flow.
class ResetPasswordViewModel extends BaseViewModel {
  ResetPasswordViewModel({required AuthService authService})
    : _authService = authService;

  final AuthService _authService;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  String _error = '';
  bool _isLoading = false;

  String get error => _error;
  bool get isLoading => _isLoading;

  void clearError() {
    if (_error.isEmpty) return;
    _error = '';
    notifyStateChanged();
  }

  /// Sends a password-reset OTP. Returns the backend response message on
  /// success, or `null` when validation or the request fails.
  Future<String?> sendResetOtp() async {
    if (_isLoading || !(formKey.currentState?.validate() ?? false)) {
      return null;
    }

    _isLoading = true;
    _error = '';
    notifyStateChanged();

    try {
      final data = await _authService.sendOtp(emailController.text.trim());
      if (data['status'] == 200) {
        return data['message']?.toString() ?? 'OTP sent successfully';
      }
      _error =
          data['message']?.toString() ??
          'Failed to send OTP. Please try again.';
      return null;
    } catch (_) {
      _error = 'An error occurred. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  void clearEmail() {
    emailController.clear();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
