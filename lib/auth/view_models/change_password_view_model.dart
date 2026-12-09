import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing the change-password form submission.
class ChangePasswordViewModel extends BaseViewModel {
  ChangePasswordViewModel({required AuthService authService, this.email})
    : _authService = authService;

  final AuthService _authService;
  final String? email;

  final formKey = GlobalKey<FormState>();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> changePassword() async {
    if (_isLoading || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyStateChanged();

    try {
      final result = await _authService.updatePassword({
        'email': email,
        'new_password': newPasswordController.text,
      });
      if (result['status'] == 200) {
        return true;
      }
      _error = result['message']?.toString() ?? 'Failed to change password';
      return false;
    } catch (e) {
      _error = 'An error occurred: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
