import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing user profile retrieval, editing, password updates, and logout.
class ProfileViewModel extends BaseViewModel {
  ProfileViewModel({required AuthService authService})
    : _authService = authService;

  final AuthService _authService;

  final formKey = GlobalKey<FormState>();
  final passwordFormKey = GlobalKey<FormState>();
  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isLoading = true;
  bool _isUpdatingProfile = false;
  bool _isUpdatingPassword = false;
  bool _isLoggingOut = false;
  Object? _profileError;
  Map<String, dynamic>? _profile;

  bool get isLoading => _isLoading;
  bool get isUpdatingProfile => _isUpdatingProfile;
  bool get isUpdatingPassword => _isUpdatingPassword;
  bool get isLoggingOut => _isLoggingOut;
  Object? get profileError => _profileError;
  Map<String, dynamic>? get profile => _profile;

  Future<void> loadProfile() async {
    _isLoading = true;
    _profileError = null;
    notifyStateChanged();

    try {
      final profile = await _authService.getProfile();
      _profile = profile;
      firstnameController.text = profile['firstname']?.toString() ?? '';
      lastnameController.text = profile['lastname']?.toString() ?? '';
      emailController.text = profile['email']?.toString() ?? '';
    } catch (error) {
      _profileError = error;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  Future<bool> updateProfile() async {
    if (_isUpdatingProfile || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isUpdatingProfile = true;
    notifyStateChanged();

    try {
      await _authService.updateProfile({
        'firstname': firstnameController.text,
        'lastname': lastnameController.text,
        'email': emailController.text,
      });
      _profile = {
        ...?_profile,
        'firstname': firstnameController.text,
        'lastname': lastnameController.text,
        'email': emailController.text,
      };
      return true;
    } catch (_) {
      return false;
    } finally {
      _isUpdatingProfile = false;
      notifyStateChanged();
    }
  }

  Future<bool> updatePassword() async {
    if (_isUpdatingPassword ||
        !(passwordFormKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isUpdatingPassword = true;
    notifyStateChanged();

    try {
      await _authService.updatePassword({
        'current_password': passwordController.text,
        'new_password': newPasswordController.text,
      });
      passwordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      return true;
    } catch (_) {
      return false;
    } finally {
      _isUpdatingPassword = false;
      notifyStateChanged();
    }
  }

  Future<bool> logout() async {
    if (_isLoggingOut) return false;

    _isLoggingOut = true;
    notifyStateChanged();

    try {
      final data = await _authService.logout();
      return data['status'] == 200;
    } catch (_) {
      return false;
    } finally {
      _isLoggingOut = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    firstnameController.dispose();
    lastnameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
