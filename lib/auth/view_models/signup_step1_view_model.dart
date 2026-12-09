import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing the email pre-check in signup step 1.
class SignupStep1ViewModel extends BaseViewModel {
  SignupStep1ViewModel({required AuthService authService})
    : _authService = authService;

  final AuthService _authService;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Checks email availability / prefilled details. Returns the signup payload
  /// map on success, or `null` on validation/request failure.
  Future<Map<String, dynamic>?> submitEmail() async {
    if (_isLoading || !(formKey.currentState?.validate() ?? false)) {
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyStateChanged();

    try {
      final email = emailController.text.trim();
      final result = await _authService.signupStep1(email);
      final status = result['status'] as int? ?? 500;

      if ((status >= 200 && status < 300) || status == 404) {
        final responseData = result['data'] as Map<String, dynamic>? ?? {};
        final nestedData = responseData['data'];
        final signupData = <String, dynamic>{
          if (nestedData is Map)
            ...Map<String, dynamic>.from(nestedData)
          else
            ...responseData,
        };
        signupData['email'] = email;
        return signupData;
      }

      _errorMessage =
          result['message']?.toString() ?? 'Unable to check this email.';
      return null;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
