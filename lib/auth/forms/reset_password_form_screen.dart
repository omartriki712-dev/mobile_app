import 'package:material_ui/material_ui.dart';

class ResetPasswordFormWidget extends StatefulWidget {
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
  State<ResetPasswordFormWidget> createState() =>
      _ResetPasswordFormWidgetState();
}

class _ResetPasswordFormWidgetState extends State<ResetPasswordFormWidget> {
  bool _obscureNewPassword = true;
  bool _obscureConfirmNewPassword = true;

  void _toggleObscureText(String field) {
    setState(() {
      switch (field) {
        case 'new':
          _obscureNewPassword = !_obscureNewPassword;
          break;
        case 'confirm':
          _obscureConfirmNewPassword = !_obscureConfirmNewPassword;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: widget.newPasswordController,
          obscureText: _obscureNewPassword,
          decoration: InputDecoration(
            hintText: 'New Password',
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => _toggleObscureText('new'),
            ),
          ),
          validator: widget.newPasswordValidator,
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: widget.confirmNewPasswordController,
          obscureText: _obscureConfirmNewPassword,
          decoration: InputDecoration(
            hintText: 'Confirm New Password',
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmNewPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () => _toggleObscureText('confirm'),
            ),
          ),
          validator: widget.confirmNewPasswordValidator,
        ),
      ],
    );
  }
}
