import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/auth/view_models/reset_password_view_model.dart';
import 'package:provider/provider.dart';

class ResetPasswordForm extends StatelessWidget {
  const ResetPasswordForm({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ResetPasswordViewModel>(
      create: (context) =>
          ResetPasswordViewModel(authService: context.read<AuthService>()),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatelessWidget {
  const _ResetPasswordView();

  Future<void> _submit(
    BuildContext context,
    ResetPasswordViewModel viewModel,
  ) async {
    final email = viewModel.emailController.text.trim();
    final message = await viewModel.sendResetOtp();
    if (message == null || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pushNamed(
      context,
      '/otp_verify',
      arguments: {'email': email},
    );
    viewModel.clearEmail();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ResetPasswordViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              width: 400,
              padding: const EdgeInsets.all(30.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: Form(
                key: viewModel.formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Reset Password',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (viewModel.error.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.error,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                viewModel.error,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onErrorContainer,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: viewModel.clearError,
                              child: Icon(
                                Icons.close,
                                color: Theme.of(context).colorScheme.error,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (viewModel.error.isNotEmpty) const SizedBox(height: 20),
                    TextFormField(
                      controller: viewModel.emailController,
                      enabled: !viewModel.isLoading,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'The Email is required';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'Email',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: viewModel.isLoading
                          ? null
                          : () => _submit(context, viewModel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: viewModel.isLoading
                            ? Colors.blue.shade300
                            : Colors.blue,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: viewModel.isLoading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Sending OTP...',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            )
                          : const Text(
                              'Send Reset Otp code',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                    const SizedBox(height: 30),
                    TextButton(
                      onPressed: viewModel.isLoading
                          ? null
                          : () => Navigator.pushNamed(context, '/login'),
                      child: Text(
                        'Back to Sign In',
                        style: TextStyle(
                          color: viewModel.isLoading
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
