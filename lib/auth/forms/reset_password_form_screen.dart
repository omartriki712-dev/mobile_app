import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/view_models/reset_password_fields_view_model.dart';
import 'package:provider/provider.dart';

class ResetPasswordFormWidget extends StatelessWidget {
  final TextEditingController newPasswordController;
  final TextEditingController confirmNewPasswordController;
  final String? Function(String?)? newPasswordValidator;
  final String? Function(String?)? confirmNewPasswordValidator;

  const ResetPasswordFormWidget({
    super.key,
    required this.newPasswordController,
    required this.confirmNewPasswordController,
    this.newPasswordValidator,
    this.confirmNewPasswordValidator,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ResetPasswordFieldsViewModel>(
      create: (_) => ResetPasswordFieldsViewModel(),
      child: _ResetPasswordFieldsView(
        newPasswordController: newPasswordController,
        confirmNewPasswordController: confirmNewPasswordController,
        newPasswordValidator: newPasswordValidator,
        confirmNewPasswordValidator: confirmNewPasswordValidator,
      ),
    );
  }
}

class _ResetPasswordFieldsView extends StatelessWidget {
  const _ResetPasswordFieldsView({
    required this.newPasswordController,
    required this.confirmNewPasswordController,
    this.newPasswordValidator,
    this.confirmNewPasswordValidator,
  });

  final TextEditingController newPasswordController;
  final TextEditingController confirmNewPasswordController;
  final String? Function(String?)? newPasswordValidator;
  final String? Function(String?)? confirmNewPasswordValidator;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ResetPasswordFieldsViewModel>();

    return Column(
      children: [
        TextFormField(
          controller: newPasswordController,
          obscureText: viewModel.obscureNewPassword,
          decoration: InputDecoration(
            hintText: 'New Password',
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                viewModel.obscureNewPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: viewModel.toggleNewPasswordVisibility,
            ),
          ),
          validator: newPasswordValidator,
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: confirmNewPasswordController,
          obscureText: viewModel.obscureConfirmNewPassword,
          decoration: InputDecoration(
            hintText: 'Confirm New Password',
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                viewModel.obscureConfirmNewPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: viewModel.toggleConfirmPasswordVisibility,
            ),
          ),
          validator: confirmNewPasswordValidator,
        ),
      ],
    );
  }
}
