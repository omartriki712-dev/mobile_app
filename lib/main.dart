import 'package:flutter/material.dart';
import 'package:mobile_app/data/api/category_api_repository.dart';
import 'package:mobile_app/data/api/invoice_api_repository.dart';
import 'package:mobile_app/data/api/leaderboard_api_repository.dart';
import 'package:mobile_app/data/api/supplier_api_repository.dart';
import 'package:mobile_app/data/api/vat_report_api_repository.dart';
import 'package:mobile_app/router.dart';
import 'package:mobile_app/screens/splash_screen.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/category_service.dart';
import 'package:mobile_app/services/invoice_service.dart';
import 'package:mobile_app/services/leaderboard_service.dart';
import 'package:mobile_app/services/supplier_service.dart';
import 'package:mobile_app/services/vat_report_service.dart';
import 'package:provider/provider.dart';
import 'data/api/api_client.dart';
import 'package:google_fonts/google_fonts.dart';

const isDevelopment = true;

const apiUrl = !isDevelopment ? 'https://35b417d98dd0.ngrok-free.app/' : 'https://qrcode-scanner.ai-business-dev.tech';


final apiClient = ApiClient(
  baseUrl:
  "$apiUrl/wp-json/invoice-scan/v2",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService(
    baseUrl:
    "$apiUrl/wp-json/invoice-scan/v2/auth",
  );
  await authService.loadInitialToken();

  runApp(
    ChangeNotifierProvider.value(value: authService, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isCheckingAuth) {
          return const MaterialApp(home: SplashScreen());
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
        Provider<CategoryApiRepository>(
          create: (_) => CategoryApiRepository(apiClient),
        ),
        Provider<SupplierApiRepository>(
          create: (_) => SupplierApiRepository(apiClient),
        ),
        Provider<InvoiceApiRepository>(
          create: (_) => InvoiceApiRepository(apiClient: apiClient),
        ),
        Provider<LeaderboardApiRepository>(
          create: (_) => LeaderboardApiRepository(apiClient),
        ),
        Provider<VatReportApiRepository>(
          create: (_) => VatReportApiRepository(apiClient),
        ),
        Provider<CategoryService>(
          create: (context) =>
              CategoryService(apiRepo: context.read<CategoryApiRepository>()),
        ),
        Provider<SupplierService>(
          create: (context) =>
              SupplierService(apiRepo: context.read<SupplierApiRepository>()),
        ),
        Provider<InvoiceService>(
          create: (context) =>
              InvoiceService(apiRepo: context.read<InvoiceApiRepository>()),
        ),
        Provider<LeaderboardService>(
          create: (context) =>
              LeaderboardService(apiRepo: context.read<LeaderboardApiRepository>()),
        ),
        Provider<VatReportService>(
          create: (context) =>
              VatReportService(apiRepo: context.read<VatReportApiRepository>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        initialRoute: '/',
        onGenerateRoute: AppRouter.generateMainRoute,
      ),
    );
  }
}

// The MaterialApp for the authentication flow
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      initialRoute: '/',
      onGenerateRoute: AppRouter.generateAuthRoute,
    );
  }
}

// Helper to build the theme to avoid code duplication
ThemeData _buildTheme(Brightness brightness) {
  final baseTheme = ThemeData(brightness: brightness);
  return baseTheme.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: brightness,
    ),
  );
}
