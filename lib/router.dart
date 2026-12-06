import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/pages/change_password_screen.dart';
import 'package:mobile_app/auth/pages/login_screen.dart';
import 'package:mobile_app/auth/pages/otp_verification_screen.dart';
import 'package:mobile_app/auth/pages/profile_screen.dart';
import 'package:mobile_app/auth/pages/reset_password_screen.dart';
import 'package:mobile_app/auth/pages/signup_step1_screen.dart';
import 'package:mobile_app/auth/pages/signup_step2_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/categories_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/dashboard_screen.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/employees_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/departments_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/department_form_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/edit_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/add_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/employee_invoices_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/employer_invoices_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/invoice_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/invoice_employer_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics/employee_expenses_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics/employee_vat_rate_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics/employer_expenses_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics/employer_vat_rate_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics/vat_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/suppliers_screen.dart';
import 'package:mobile_app/public/pages/maintenance_screen.dart';
import 'package:mobile_app/public/pages/onboarding_first_screen.dart';
import 'package:mobile_app/public/pages/onboarding_screen.dart';
import 'package:mobile_app/public/pages/privacy_policy_screen.dart';
import 'package:mobile_app/screens/leaderboard.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/statistics_screen.dart';
import 'package:mobile_app/widgets/role_based_page.dart';
import 'package:mobile_app/widgets/employer_only_page.dart';

class AppRouter {
  // --- Route Maps ---

  // Routes for the Authentication App
  static final Map<String, WidgetBuilder> _authRoutes = {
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

  // Routes for the Main Application (top-level screens)
  static final Map<String, WidgetBuilder> _mainScreenRoutes = {
    '/': (context) => const DashboardScreen(),
    '/dashboard': (context) => const DashboardScreen(),
    '/maintenance': (context) => const MaintenanceScreen(),
    '/dashboard/qrcode-scanner/invoices/employee': (context) =>
        const InvoiceEmployeePage(),
    '/dashboard/plugins/qrcode_scanner/invoice/employee': (context) =>
        const InvoiceEmployeePage(),
    '/dashboard/plugins/qrcode_scanner/invoice/employer': (context) =>
        const InvoiceEmployerPage(),
  };

  // Routes for the content area inside DashboardScreen's nested Navigator.
  static final Map<String, WidgetBuilder> _appContentRoutes = {
    // Tab Routes
    '/expenses': (context) => const RoleBasedPage(
      employeePage: EmployeeExpensesScreen(),
      employerPage: EmployerExpensesScreen(),
    ),
    '/invoices': (context) => const RoleBasedPage(
      employeePage: EmployeeInvoicesScreen(),
      employerPage: EmployerInvoicesScreen(),
    ),
    '/form': (context) => const RoleBasedPage(
      employeePage: InvoiceEmployeePage(),
      employerPage: InvoiceEmployerPage(),
    ),
    '/dashboard/plugins/qrcode_scanner/invoice/employee': (context) =>
        const InvoiceEmployeePage(),
    '/dashboard/plugins/qrcode_scanner/invoice/employer': (context) =>
        const InvoiceEmployerPage(),
    '/statistics': (context) => const StatisticsScreen(),
    '/employees': (context) => const EmployerOnlyPage(child: EmployeesPage()),
    '/employees/create': (context) =>
        const EmployerOnlyPage(child: AddEmployeePage()),
    '/departments': (context) =>
        const EmployerOnlyPage(child: DepartmentsPage()),
    '/departments/create': (context) => const EmployerOnlyPage(
      child: DepartmentFormPage(),
    ),
    '/employees/edit': (context) => EmployerOnlyPage(
      child: EditEmployeePage(
        employee: ModalRoute.of(context)!.settings.arguments! as Employee,
      ),
    ),
    '/departments/edit': (context) => EmployerOnlyPage(
      child: DepartmentFormPage(
        department: ModalRoute.of(context)!.settings.arguments! as Department,
      ),
    ),
    '/profile': (context) => const ProfileScreen(),
    // Drawer and other nested routes
    '/vat': (context) => const VatScreen(),
    '/vat-rate': (context) => const RoleBasedPage(
      employeePage: EmployeeVatRateScreen(),
      employerPage: EmployerVatRateScreen(),
    ),
    '/categories': (context) => const CategoriesScreen(),
    '/suppliers': (context) => const SuppliersScreen(),
    '/leaderboard': (context) => const Leaderboard(),
    '/privacy-policy': (context) =>
        const PrivacyPolicyScreen(showAppBar: false),
    '/maintenance': (context) => const MaintenanceScreen(),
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
    return MaterialPageRoute(
      builder: _mainScreenRoutes['/']!,
      settings: settings,
    );
  }

  // Generates routes for the nested Navigator inside DashboardScreen.
  static Route<dynamic> generateTabRoute(RouteSettings settings) {
    final builder = _appContentRoutes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(
      builder: _appContentRoutes['/expenses']!,
      settings: settings,
    );
  }
}
