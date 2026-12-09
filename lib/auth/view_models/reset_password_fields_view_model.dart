import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel tracking password obscure toggles in [ResetPasswordFormWidget].
class ResetPasswordFieldsViewModel extends BaseViewModel {
  bool _obscureNewPassword = true;
  bool _obscureConfirmNewPassword = true;

  bool get obscureNewPassword => _obscureNewPassword;
  bool get obscureConfirmNewPassword => _obscureConfirmNewPassword;

  void toggleNewPasswordVisibility() {
    _obscureNewPassword = !_obscureNewPassword;
    notifyStateChanged();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmNewPassword = !_obscureConfirmNewPassword;
    notifyStateChanged();
  }
}
