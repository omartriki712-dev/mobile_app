import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/pages/profile_screen.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/add_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/department_form_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/departments_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/edit_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/pages/employees_page.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/layouts/dashboard_layout.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/categories_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/dashboard_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoice_employee_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoice_employer_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoices_list_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/scan_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/expenses_list_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/statistics_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/vat_rate_analysis_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/vat_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/suppliers_screen.dart';
import 'package:mobile_app/screens/leaderboard.dart';
import 'package:mobile_app/widgets/employer_only_page.dart';
import 'package:mobile_app/widgets/role_based_page.dart';

class SecuredRouter {
  static final Map<String, WidgetBuilder> _mainRoutes = {
    '/dashboard': (context) => const DashboardLayout(),
    '/dashboard/plugins/qrcode-scanner/scan': (context) => const ScanScreen(),
    '/dashboard/plugins/qrcode-scanner/invoice/employee': (context) =>
        const InvoiceEmployeePage(),
    '/dashboard/plugins/qrcode-scanner/invoice/employer': (context) =>
        const InvoiceEmployerPage(),
  };

  static final Map<String, WidgetBuilder> _tabRoutes = {
    '/dashboard/plugins/qrcode-scanner/overview': (context) =>
        const DashboardPage(),
    '/dashboard/plugins/qrcode-scanner/expenses': (context) =>
        const RoleBasedPage(
          employeePage: ExpensesListPage(),
          employerPage: ExpensesListPage(showEmployee: true),
        ),
    '/dashboard/plugins/qrcode-scanner/invoices': (context) =>
        const RoleBasedPage(
          employeePage: InvoicesListPage(
            editRoute: '/dashboard/plugins/qrcode-scanner/invoice/employee',
          ),
          employerPage: InvoicesListPage(
            editRoute: '/dashboard/plugins/qrcode-scanner/invoice/employer',
            showEmployee: true,
          ),
        ),
    '/dashboard/plugins/qrcode-scanner/employee/invoices': (context) =>
        const InvoicesListPage(
          editRoute: '/dashboard/plugins/qrcode-scanner/invoice/employee',
        ),
    '/dashboard/plugins/qrcode-scanner/employer/invoices': (context) =>
        const InvoicesListPage(
          editRoute: '/dashboard/plugins/qrcode-scanner/invoice/employer',
          showEmployee: true,
        ),
    '/dashboard/plugins/qrcode-scanner/form': (context) => const RoleBasedPage(
      employeePage: InvoiceEmployeePage(),
      employerPage: InvoiceEmployerPage(),
    ),
    '/dashboard/plugins/qrcode-scanner/scan': (context) => const ScanScreen(),
    '/dashboard/plugins/qrcode-scanner/invoice/employee': (context) =>
        const InvoiceEmployeePage(),
    '/dashboard/plugins/qrcode-scanner/invoice/employer': (context) =>
        const InvoiceEmployerPage(),
    '/dashboard/plugins/qrcode-scanner/statistics': (context) =>
        const StatisticsScreen(),
    '/dashboard/plugins/hr/employees': (context) =>
        const EmployerOnlyPage(child: EmployeesPage()),
    '/dashboard/plugins/hr/employees/create': (context) =>
        const EmployerOnlyPage(child: AddEmployeePage()),
    '/dashboard/plugins/hr/departments': (context) =>
        const EmployerOnlyPage(child: DepartmentsPage()),
    '/dashboard/plugins/hr/departments/create': (context) =>
        const EmployerOnlyPage(child: DepartmentFormPage()),
    '/dashboard/plugins/hr/employees/edit': (context) => EmployerOnlyPage(
      child: EditEmployeePage(
        employee: ModalRoute.of(context)!.settings.arguments! as Employee,
      ),
    ),
    '/dashboard/plugins/hr/departments/edit': (context) => EmployerOnlyPage(
      child: DepartmentFormPage(
        department: ModalRoute.of(context)!.settings.arguments! as Department,
      ),
    ),
    '/dashboard/profile': (context) => const ProfileScreen(),
    '/dashboard/plugins/qrcode-scanner/vat': (context) => const VatScreen(),
    '/dashboard/plugins/qrcode-scanner/vat-rate': (context) =>
        const RoleBasedPage(
          employeePage: VatRateAnalysisPage(showEmployeeFilter: false),
          employerPage: VatRateAnalysisPage(showEmployeeFilter: true),
        ),
    '/dashboard/plugins/qrcode-scanner/categories': (context) =>
        const CategoriesScreen(),
    '/dashboard/plugins/qrcode-scanner/suppliers': (context) =>
        const SuppliersScreen(),
    '/dashboard/leaderboard': (context) => const Leaderboard()
  };

  static Route<dynamic> generateMainRoute(RouteSettings settings) {
    final builder = _mainRoutes[settings.name] ?? _mainRoutes['/dashboard']!;
    return MaterialPageRoute(builder: builder, settings: settings);
  }

  static Route<dynamic> generateTabRoute(RouteSettings settings) {
    final builder =
        _tabRoutes[settings.name] ??
        _tabRoutes['/dashboard/plugins/qrcode-scanner/overview']!;
    return MaterialPageRoute(builder: builder, settings: settings);
  }
}
