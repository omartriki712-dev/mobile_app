import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel resolving the signed-in user's role for role-gated pages.
class RoleAccessViewModel extends BaseViewModel {
  RoleAccessViewModel({required AuthService authService})
    : _authService = authService;

  final AuthService _authService;

  bool _isLoading = true;
  Object? _error;
  String? _role;

  bool get isLoading => _isLoading;
  Object? get error => _error;
  String? get role => _role;

  bool get isEmployer => _role?.toLowerCase() == 'employer';
  bool get isEmployerOrAdmin {
    final normalized = _role?.toLowerCase();
    return normalized == 'admin' || normalized == 'employer';
  }

  Future<void> loadRole() async {
    _isLoading = true;
    _error = null;
    notifyStateChanged();

    try {
      final storedRole = await _authService.getRole();
      if (storedRole != null && storedRole.isNotEmpty) {
        _role = storedRole;
      } else {
        final profile = await _authService.getProfile();
        _role = profile['role']?.toString();
      }
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }
}
