import 'package:flutter/material.dart';
import 'package:mobile_app/screens/app_shell.dart';
import 'package:mobile_app/screens/auth/change_password_screen.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/profile_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';
import 'package:mobile_app/screens/auth/signup_screen.dart';
import 'package:mobile_app/screens/categories_screen.dart';
import 'package:mobile_app/screens/expenses_screen.dart';
import 'package:mobile_app/screens/form_screen.dart';
import 'package:mobile_app/screens/invoices_screen.dart';
import 'package:mobile_app/screens/leaderboard.dart';
import 'package:mobile_app/screens/scan_screen.dart';
import 'package:mobile_app/screens/statistics_screen.dart';
import 'package:mobile_app/screens/suppliers_screen.dart';
import 'package:mobile_app/screens/vat_screen.dart';

class AppRouter {
  // --- Route Maps ---

  // Routes for the Authentication App
  static final Map<String, WidgetBuilder> _authRoutes = {
    '/': (context) => const LoginScreen(),
    '/login': (context) => const LoginScreen(),
    '/signup': (context) => const SignupScreen(),
    '/reset-password': (context) => const ResetPasswordScreen(),
    '/otp_verify': (context) => const OtpVerificationScreen(),
    '/change_password': (context) => const ChangePasswordScreen(),
  };

  // Routes for the Main Application (top-level screens)
  static final Map<String, WidgetBuilder> _mainScreenRoutes = {
    '/': (context) => const AppShell(),
    '/scan': (context) => const ScanScreen(),
    '/form': (context) => const FormScreen(),
  };

  // Routes for the content area inside AppShell (handled by the nested Navigator)
  static final Map<String, WidgetBuilder> _appContentRoutes = {
    // Tab Routes
    '/expenses': (context) => const ExpensesScreen(),
    '/invoices': (context) => const InvoicesScreen(),
    '/form': (context) => const FormScreen(),
    '/statistics': (context) => const StatisticsScreen(),
    '/profile': (context) => const ProfileScreen(),
    // Drawer and other nested routes
    '/vat': (context) => const VatScreen(),
    '/categories': (context) => const CategoriesScreen(),
    '/suppliers': (context) => const SuppliersScreen(),
    '/leaderboard': (context) => const Leaderboard(),
  };

  // --- Route Generators ---

  // Generates routes for the Authentication MaterialApp
  static Route<dynamic> generateAuthRoute(RouteSettings settings) {
    final builder = _authRoutes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(builder: _authRoutes['/']!, settings: settings);
  }

  // Generates routes for the Main Application MaterialApp
  static Route<dynamic> generateMainRoute(RouteSettings settings) {
    final builder = _mainScreenRoutes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(builder: _mainScreenRoutes['/']!, settings: settings);
  }

  // Generates routes for the nested Navigator inside AppShell
  static Route<dynamic> generateTabRoute(RouteSettings settings) {
    final builder = _appContentRoutes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(
        builder: _appContentRoutes['/expenses']!, settings: settings);
  }
}
