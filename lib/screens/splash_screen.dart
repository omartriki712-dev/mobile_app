import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Ensure the widget is mounted before interacting with the context
    if (!mounted) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final isConnected = await authService.checkAuthenticated();

    // Introduce a small delay to show the splash screen
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    if (isConnected) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/smart_scan_invoice.png',
                height: 250,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.document_scanner_outlined,
                    size: 150,
                    color: Colors.white,
                  );
                },
              ),
              const SizedBox(height: 40),
              Text(
                'Smart Scan Invoice',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your smart solution for managing invoices',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white.withAlpha(204),
                ),
              ),
              const SizedBox(height: 60),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
