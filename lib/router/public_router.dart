import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/pages/change_password_screen.dart';
import 'package:mobile_app/auth/pages/login_screen.dart';
import 'package:mobile_app/auth/pages/otp_verification_screen.dart';
import 'package:mobile_app/auth/pages/reset_password_screen.dart';
import 'package:mobile_app/auth/pages/signup_step1_screen.dart';
import 'package:mobile_app/auth/pages/signup_step2_screen.dart';
import 'package:mobile_app/public/pages/maintenance_screen.dart';
import 'package:mobile_app/public/pages/onboarding_first_screen.dart';
import 'package:mobile_app/public/pages/onboarding_screen.dart';
import 'package:mobile_app/public/pages/privacy_policy_screen.dart';

class PublicRouter {
  static final Map<String, WidgetBuilder> _routes = {
    '/onboarding': (context) => const OnboardingFirstScreen(),
    '/onboarding/security': (context) => const OnboardingScreen(),
    '/': (context) => const LoginScreen(),
    '/auth': (context) => const LoginScreen(),
    '/auth/login': (context) => const LoginScreen(),
    '/auth/signup/step1': (context) => const SignupStep1Screen(),
    '/auth/signup/step2': (context) => const SignupStep2Screen(),
    '/auth/reset-password': (context) => const ResetPasswordScreen(),
    '/auth/otp_verify': (context) => const OtpVerificationScreen(),
    '/auth/change_password': (context) => const ChangePasswordScreen(),
    '/privacy-policy': (context) => const PrivacyPolicyScreen(showAppBar: true),
    '/maintenance': (context) => const MaintenanceScreen(),
  };

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final builder = _routes[settings.name] ?? _routes['/']!;
    return MaterialPageRoute(builder: builder, settings: settings);
  }
}
