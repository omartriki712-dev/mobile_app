import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:provider/provider.dart';

class ResetPasswordForm extends StatefulWidget {
  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
  const ResetPasswordForm({super.key});
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  late TextEditingController _emailController;
  late AuthService _authService;
  final _form = GlobalKey<FormState>();
  late String _error = '';
  late bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _authService = Provider.of<AuthService>(context, listen: false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetOtp() {
    if (_form.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _error = '';
      });
      _authService
          .sendOtp(_emailController.text.trim())
          .then((data) {
        if (!mounted) return;
        if (data['status'] == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'OTP sent successfully'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushNamed(
            context,
            '/otp_verify',
            arguments: {'email': _emailController.text.trim()},
          );
          _emailController.clear();
        } else {
          setState(() {
            _isLoading = false;
            _error =
                data['message'] ?? 'Failed to send OTP. Please try again.';
          });
        }
      })
          .catchError((error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _error = 'An error occurred. Please try again.';
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                key: _form,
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
                    if (_error.isNotEmpty)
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
                                _error,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onErrorContainer,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _error = '';
                                });
                              },
                              child: Icon(
                                Icons.close,
                                color: Theme.of(context).colorScheme.error,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_error.isNotEmpty) const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      enabled: !_isLoading,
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
                      onPressed: _isLoading ? null : _sendResetOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLoading
                            ? Colors.blue.shade300
                            : Colors.blue,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: _isLoading
                          ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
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
                      onPressed: _isLoading
                          ? null
                          : () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: Text(
                        'Back to Sign In',
                        style: TextStyle(
                          color: _isLoading ? Colors.grey : Colors.black,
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
