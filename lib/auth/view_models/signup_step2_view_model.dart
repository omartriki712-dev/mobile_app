import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing step-2 registration controllers, visibility, and signup.
class SignupStep2ViewModel extends BaseViewModel {
  SignupStep2ViewModel({
    required AuthService authService,
    Map<String, dynamic> initialData = const {},
  }) : _authService = authService {
    firstnameController.text = _initialValue(initialData, [
      'firstname',
      'first_name',
      'firstName',
    ]);
    lastnameController.text = _initialValue(initialData, [
      'lastname',
      'last_name',
      'lastName',
    ]);
    usernameController.text = _initialValue(initialData, [
      'username',
      'user_name',
      'userName',
    ]);
    emailController.text = _initialValue(initialData, ['email']);
    phoneController.text = _initialValue(initialData, [
      'phone',
      'phone_number',
      'phoneNumber',
    ]);
    companyNameController.text = _initialValue(initialData, [
      'companyName',
      'company_name',
      'company',
    ]);
  }

  final AuthService _authService;

  final formKey = GlobalKey<FormState>();
  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final companyNameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  String? get errorMessage => _errorMessage;

  static String _initialValue(
    Map<String, dynamic> initialData,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = initialData[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }

  void togglePasswordVisibility() {
    if (_isLoading) return;
    _isPasswordVisible = !_isPasswordVisible;
    notifyStateChanged();
  }

  void toggleConfirmPasswordVisibility() {
    if (_isLoading) return;
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyStateChanged();
  }

  /// Submits the registration form. Returns `true` when signup succeeded.
  Future<bool> signup() async {
    if (_isLoading || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _errorMessage = 'Passwords do not match';
      notifyStateChanged();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyStateChanged();

    try {
      final result = await _authService.signup(
        firstnameController.text.trim(),
        lastnameController.text.trim(),
        usernameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
        companyNameController.text.trim(),
        phoneController.text.trim(),
      );

      if (result.containsKey('message') &&
          result['message']
              .toString()
              .toLowerCase()
              .contains('signup successful')) {
        return true;
      }

      _errorMessage =
          result['message']?.toString() ?? 'An unknown error occurred.';
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    companyNameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
