import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/app_theme.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/auth/view_models/signup_step2_view_model.dart';
import 'package:provider/provider.dart';

class SignupStep2Form extends StatelessWidget {
  const SignupStep2Form({super.key, this.initialData = const {}});

  final Map<String, dynamic> initialData;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SignupStep2ViewModel>(
      create: (context) => SignupStep2ViewModel(
        authService: context.read<AuthService>(),
        initialData: initialData,
      ),
      child: const _SignupStep2View(),
    );
  }
}

class _SignupStep2View extends StatelessWidget {
  const _SignupStep2View();

  Future<void> _submit(
    BuildContext context,
    SignupStep2ViewModel viewModel,
  ) async {
    final success = await viewModel.signup();
    if (!success || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account created successfully! Redirecting to login...'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SignupStep2ViewModel>();
    const Color bgGrey = Color(0xFFE9E9E9);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Form(
              key: viewModel.formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Sign up',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBlue,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: 126,
                    height: 126,
                    decoration: const BoxDecoration(
                      color: AppColors.accentBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 72,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (viewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          viewModel.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  TextFormField(
                    controller: viewModel.firstnameController,
                    enabled: !viewModel.isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'First name is required.'
                        : null,
                    decoration: _inputDecoration(
                      hintText: 'First name',
                      prefixIcon: Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.lastnameController,
                    enabled: !viewModel.isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Last name is required.'
                        : null,
                    decoration: _inputDecoration(
                      hintText: 'Last name',
                      prefixIcon: Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.usernameController,
                    enabled: !viewModel.isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Username is required.'
                        : null,
                    decoration: _inputDecoration(
                      hintText: 'Username',
                      prefixIcon: Icons.alternate_email,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.emailController,
                    enabled: !viewModel.isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) {
                      final email = v?.trim() ?? '';
                      if (email.isEmpty) return 'Email is required.';
                      if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(email)) {
                        return 'Enter a valid email address.';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.phoneController,
                    enabled: !viewModel.isLoading,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    decoration: _inputDecoration(
                      hintText: 'Phone',
                      prefixIcon: Icons.phone_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.companyNameController,
                    enabled: !viewModel.isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Company name is required.'
                        : null,
                    decoration: _inputDecoration(
                      hintText: 'Company name',
                      prefixIcon: Icons.business_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.passwordController,
                    enabled: !viewModel.isLoading,
                    obscureText: !viewModel.isPasswordVisible,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Password is required.' : null,
                    decoration: InputDecoration(
                      hintText: '••••••••••',
                      hintStyle: const TextStyle(
                        color: AppColors.inputText,
                        fontSize: 22,
                        letterSpacing: 3,
                      ),
                      filled: true,
                      fillColor: AppColors.inputGrey,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.black54,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        tooltip: viewModel.isPasswordVisible
                            ? 'Hide password'
                            : 'Show password',
                        onPressed: viewModel.isLoading
                            ? null
                            : viewModel.togglePasswordVisibility,
                        icon: Icon(
                          viewModel.isPasswordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.black54,
                          size: 20,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: viewModel.confirmPasswordController,
                    enabled: !viewModel.isLoading,
                    obscureText: !viewModel.isConfirmPasswordVisible,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(context, viewModel),
                    style: const TextStyle(
                      color: AppColors.inputText,
                      fontSize: 16,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Confirm password is required.';
                      }
                      if (v != viewModel.passwordController.text) {
                        return 'Passwords do not match.';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: '••••••••••',
                      hintStyle: const TextStyle(
                        color: AppColors.inputText,
                        fontSize: 22,
                        letterSpacing: 3,
                      ),
                      filled: true,
                      fillColor: AppColors.inputGrey,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Colors.black54,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        tooltip: viewModel.isConfirmPasswordVisible
                            ? 'Hide password'
                            : 'Show password',
                        onPressed: viewModel.isLoading
                            ? null
                            : viewModel.toggleConfirmPasswordVisibility,
                        icon: Icon(
                          viewModel.isConfirmPasswordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.black54,
                          size: 20,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: viewModel.isLoading
                          ? null
                          : () => _submit(context, viewModel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      child: viewModel.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Sign Up',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "I'm a new user. ",
                        style: TextStyle(color: Colors.black87, fontSize: 16),
                      ),
                      TextButton(
                        onPressed: viewModel.isLoading
                            ? null
                            : () => Navigator.pushReplacementNamed(
                                context,
                                '/login',
                              ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.inputText, fontSize: 15),
      filled: true,
      fillColor: AppColors.inputGrey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      prefixIcon: Icon(prefixIcon, color: Colors.black54, size: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }
}
