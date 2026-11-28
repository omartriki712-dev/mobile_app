import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/app_theme.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:provider/provider.dart';

class SignupStep2Form extends StatefulWidget {
  const SignupStep2Form({super.key, this.initialData = const {}});

  final Map<String, dynamic> initialData;

  @override
  State<SignupStep2Form> createState() => _SignupStep2FormState();
}

class _SignupStep2FormState extends State<SignupStep2Form> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _errorMessage;

  String _initialValue(List<String> keys) {
    for (final key in keys) {
      final value = widget.initialData[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _firstnameController.text = _initialValue(['firstname', 'first_name', 'firstName']);
    _lastnameController.text = _initialValue(['lastname', 'last_name', 'lastName']);
    _usernameController.text = _initialValue(['username', 'user_name', 'userName']);
    _emailController.text = _initialValue(['email']);
    _phoneController.text = _initialValue(['phone', 'phone_number', 'phoneNumber']);
    _companyNameController.text = _initialValue(['companyName', 'company_name', 'company']);
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
      final authService = Provider.of<AuthService>(context, listen: false);

    try {
      final result = await authService.signup(
        _firstnameController.text.trim(),
        _lastnameController.text.trim(),
        _usernameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
        _companyNameController.text.trim(),
        _phoneController.text.trim(),
      );

      if (!mounted) return;

      if (result.containsKey('message') &&
          result['message'].toString().toLowerCase().contains('signup successful')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully! Redirecting to login...'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'An unknown error occurred.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'An unexpected error occurred: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color bgGrey = Color(0xFFE9E9E9);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Form(
              key: _formKey,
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
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  // First Name
                  TextFormField(
                    controller: _firstnameController,
                    enabled: !_isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) => v == null || v.trim().isEmpty ? 'First name is required.' : null,
                    decoration: _inputDecoration(hintText: 'First name', prefixIcon: Icons.person_outline),
                  ),
                  const SizedBox(height: 14),
                  // Last Name
                  TextFormField(
                    controller: _lastnameController,
                    enabled: !_isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Last name is required.' : null,
                    decoration: _inputDecoration(hintText: 'Last name', prefixIcon: Icons.person_outline),
                  ),
                  const SizedBox(height: 14),
                  // Username
                  TextFormField(
                    controller: _usernameController,
                    enabled: !_isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Username is required.' : null,
                    decoration: _inputDecoration(hintText: 'Username', prefixIcon: Icons.alternate_email),
                  ),
                  const SizedBox(height: 14),
                  // Email
                  TextFormField(
                    controller: _emailController,
                    enabled: !_isLoading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) {
                      final email = v?.trim() ?? '';
                      if (email.isEmpty) return 'Email is required.';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                        return 'Enter a valid email address.';
                      }
                      return null;
                    },
                    decoration: _inputDecoration(hintText: 'Email', prefixIcon: Icons.email_outlined),
                  ),
                  const SizedBox(height: 14),
                  // Phone
                  TextFormField(
                    controller: _phoneController,
                    enabled: !_isLoading,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    decoration: _inputDecoration(hintText: 'Phone', prefixIcon: Icons.phone_outlined),
                  ),
                  const SizedBox(height: 14),
                  // Company Name
                  TextFormField(
                    controller: _companyNameController,
                    enabled: !_isLoading,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Company name is required.' : null,
                    decoration: _inputDecoration(hintText: 'Company name', prefixIcon: Icons.business_outlined),
                  ),
                  const SizedBox(height: 14),
                  // Password
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_isLoading,
                    obscureText: !_isPasswordVisible,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) => v == null || v.isEmpty ? 'Password is required.' : null,
                    decoration: InputDecoration(
                      hintText: '••••••••••',
                      hintStyle: const TextStyle(color: AppColors.inputText, fontSize: 22, letterSpacing: 3),
                      filled: true,
                      fillColor: AppColors.inputGrey,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.black54, size: 20),
                      suffixIcon: IconButton(
                        tooltip: _isPasswordVisible ? 'Hide password' : 'Show password',
                        onPressed: _isLoading ? null : () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.black54, size: 20),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Confirm Password
                  TextFormField(
                    controller: _confirmPasswordController,
                    enabled: !_isLoading,
                    obscureText: !_isConfirmPasswordVisible,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _signup(),
                    style: const TextStyle(color: AppColors.inputText, fontSize: 16),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Confirm password is required.';
                      if (v != _passwordController.text) return 'Passwords do not match.';
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: '••••••••••',
                      hintStyle: const TextStyle(color: AppColors.inputText, fontSize: 22, letterSpacing: 3),
                      filled: true,
                      fillColor: AppColors.inputGrey,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.black54, size: 20),
                      suffixIcon: IconButton(
                        tooltip: _isConfirmPasswordVisible ? 'Hide password' : 'Show password',
                        onPressed: _isLoading ? null : () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                        icon: Icon(_isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.black54, size: 20),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Sign Up',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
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
                        onPressed: _isLoading ? null : () => Navigator.pushReplacementNamed(context, '/login'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(color: AppColors.accentBlue, fontSize: 16, fontWeight: FontWeight.w600),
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
      hintStyle: TextStyle(color: AppColors.inputText, fontSize: 15),
      filled: true,
      fillColor: AppColors.inputGrey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      prefixIcon: Icon(prefixIcon, color: Colors.black54, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    );
  }
}
