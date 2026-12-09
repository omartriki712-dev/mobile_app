import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/app_theme.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/apis/department_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/apis/employee_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/expenses_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/category_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/supplier_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/category_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/supplier_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/expenses_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/statistics_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/apis/statistics_api_repository.dart';
import 'package:mobile_app/data/api/leaderboard_api_repository.dart';
import 'package:mobile_app/data/api/vat_report_api_repository.dart';
import 'package:mobile_app/public/pages/maintenance_screen.dart';
import 'package:mobile_app/router/public_router.dart';
import 'package:mobile_app/router/secured_router.dart';
import 'package:mobile_app/public/pages/splash_screen.dart';
import 'package:mobile_app/services/leaderboard_service.dart';
import 'package:mobile_app/services/maintenance_service.dart';
import 'package:mobile_app/services/vat_report_service.dart';
import 'package:provider/provider.dart';

import 'data/api/api_client.dart';

late final ApiClient apiClient;
late final ApiClient hrApiClient;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const envFile = kDebugMode ? '.env' : 'assets/.env.mobile';
  await dotenv.load(fileName: envFile);

  // Force light mode status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  apiClient = ApiClient(
    baseUrl: _requiredEndpoint('BACKEND_QRCODE_SCANNER_URL'),
  );
  hrApiClient = ApiClient(baseUrl: _requiredEndpoint('BACKEND_HR_URL'));
  final authUrl = _requiredEndpoint('BACKEND_AUTH_URL');
  final authService = AuthService(baseUrl: authUrl);
  final maintenanceService = MaintenanceService(
    configBaseUrl: MaintenanceService.resolveConfigBaseUrl(
      explicitConfigUrl: Platform.environment['BACKEND_CONFIG_URL'],
      fallbackServiceUrl: authUrl,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider<MaintenanceService>.value(
          value: maintenanceService,
        ),
      ],
      child: const MyApp(),
    ),
  );

  await Future.wait([
    authService.loadInitialToken(),
    maintenanceService.checkMaintenanceMode(),
    Future<void>.delayed(const Duration(seconds: 3)),
  ]);
}

String _requiredEndpoint(String key) {
  final value = dotenv.env[key]?.trim();
  final uri = value == null ? null : Uri.tryParse(value);
  if (value == null ||
      uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      uri.host.isEmpty) {
    throw StateError('Missing or invalid $key in environment file.');
  }
  return value.replaceFirst(RegExp(r'/+$'), '');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthService, MaintenanceService>(
      builder: (context, authService, maintenanceService, child) {
        if (authService.isCheckingAuth) {
          return MaterialApp(
            home: const SplashScreen(),
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: ThemeMode.light,
          );
        }
        if (maintenanceService.isInMaintenance) {
          return MaterialApp(
            home: MaintenanceScreen(
              isChecking: maintenanceService.isChecking,
              statusMessage: maintenanceService.statusMessage,
              onRetry: maintenanceService.refreshStatus,
            ),
            debugShowCheckedModeBanner: false,
            title: 'Expense Tracker',
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: ThemeMode.light,
          );
        }
        return authService.isLoggedIn ? const MainApp() : const AuthApp();
      },
    );
  }
}

// The MaterialApp for the authenticated part of the app
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<EmployeeApiRepository>(
          create: (_) => EmployeeApiRepository(hrApiClient),
        ),
        Provider<EmployeesActions>(
          create: (context) => EmployeesActions(
            apiRepository: context.read<EmployeeApiRepository>(),
          ),
        ),
        Provider<DepartmentApiRepository>(
          create: (_) => DepartmentApiRepository(hrApiClient),
        ),
        Provider<DepartmentsActions>(
          create: (context) => DepartmentsActions(
            apiRepository: context.read<DepartmentApiRepository>(),
          ),
        ),
        Provider<CategoryApiRepository>(
          create: (_) => CategoryApiRepository(apiClient),
        ),
        Provider<SupplierApiRepository>(
          create: (_) => SupplierApiRepository(apiClient),
        ),
        Provider<InvoiceApiRepository>(
          create: (_) => InvoiceApiRepository(apiClient: apiClient),
        ),
        Provider<ExpensesApiRepository>(
          create: (_) => ExpensesApiRepository(apiClient: apiClient),
        ),
        Provider<StatisticsApiRepository>(
          create: (context) => StatisticsApiRepository(
            invoices: context.read<InvoiceApiRepository>(),
            expenses: context.read<ExpensesApiRepository>(),
            suppliers: context.read<SupplierApiRepository>(),
            categories: context.read<CategoryApiRepository>(),
          ),
        ),
        Provider<StatisticsActions>(
          create: (context) => StatisticsActions(
            apiRepo: context.read<StatisticsApiRepository>(),
          ),
        ),
        Provider<LeaderboardApiRepository>(
          create: (_) => LeaderboardApiRepository(apiClient),
        ),
        Provider<VatReportApiRepository>(
          create: (_) => VatReportApiRepository(apiClient),
        ),
        Provider<CategoriesActions>(
          create: (context) =>
              CategoriesActions(apiRepo: context.read<CategoryApiRepository>()),
        ),
        Provider<SuppliersActions>(
          create: (context) =>
              SuppliersActions(apiRepo: context.read<SupplierApiRepository>()),
        ),
        Provider<CategoryService>(
          create: (context) =>
              CategoryService(apiRepo: context.read<CategoryApiRepository>()),
        ),
        Provider<SupplierService>(
          create: (context) =>
              SupplierService(apiRepo: context.read<SupplierApiRepository>()),
        ),
        Provider<InvoicesActions>(
          create: (context) =>
              InvoicesActions(apiRepo: context.read<InvoiceApiRepository>()),
        ),
        Provider<ExpensesService>(
          create: (context) =>
              ExpensesService(apiRepo: context.read<ExpensesApiRepository>()),
        ),
        Provider<LeaderboardService>(
          create: (context) => LeaderboardService(
            apiRepo: context.read<LeaderboardApiRepository>(),
          ),
        ),
        Provider<VatReportService>(
          create: (context) =>
              VatReportService(apiRepo: context.read<VatReportApiRepository>()),
        ),
      ],
      child: MaterialApp(
        builder: (_, child) => SafeArea(bottom: false, child: child!),
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeMode.light,
        initialRoute: '/dashboard',
        onGenerateRoute: SecuredRouter.generateMainRoute,
      ),
    );
  }
}

// The MaterialApp for the authentication flow
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<InvoiceApiRepository>(
          create: (_) => InvoiceApiRepository(apiClient: apiClient),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: AppTheme.theme,
        themeMode: ThemeMode.light,
        initialRoute: '/onboarding',
        onGenerateRoute: PublicRouter.generateRoute,
      ),
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  final theme = AppTheme.theme;
  return theme.copyWith(
    brightness: brightness,
    colorScheme: theme.colorScheme.copyWith(brightness: brightness),
  );
}
