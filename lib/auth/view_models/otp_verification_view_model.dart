import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel handling OTP verification and resend actions.
class OtpVerificationViewModel extends BaseViewModel {
  OtpVerificationViewModel({
    required AuthService authService,
    required this.email,
  }) : _authService = authService;

  final AuthService _authService;
  final String email;

  final formKey = GlobalKey<FormState>();
  final otpController = TextEditingController();

  String _error = '';
  bool _isLoading = false;
  bool _isResending = false;

  String get error => _error;
  bool get isLoading => _isLoading;
  bool get isResending => _isResending;

  Future<bool> verifyOtp() async {
    _isLoading = true;
    _error = '';
    notifyStateChanged();

    try {
      final data = await _authService.verifyOtp(
        email,
        otpController.text.trim(),
      );
      if (data['status'] == 200) {
        return true;
      }
      _error = data['message']?.toString() ?? 'Invalid OTP.';
      return false;
    } catch (_) {
      _error = 'An error occurred. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  Future<bool> resendOtp() async {
    _isResending = true;
    _error = '';
    notifyStateChanged();

    try {
      await _authService.sendOtp(email);
      return true;
    } catch (_) {
      _error = 'Failed to resend OTP. Try again.';
      return false;
    } finally {
      _isResending = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }
}
