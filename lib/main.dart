import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_app/data/api/category_api_repository.dart';
import 'package:mobile_app/data/api/invoice_api_repository.dart';
import 'package:mobile_app/data/api/supplier_api_repository.dart';
import 'package:mobile_app/layouts/tab_layout.dart';
import 'package:mobile_app/screens/auth/login_screen.dart';
import 'package:mobile_app/screens/auth/otp_verification_screen.dart';
import 'package:mobile_app/screens/auth/reset_password_screen.dart';
import 'package:mobile_app/screens/auth/signup_screen.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/category_service.dart';
import 'package:mobile_app/services/supplier_service.dart';
import 'package:mobile_app/services/invoice_service.dart'; // New import
import 'package:provider/provider.dart';
import 'data/api/api_client.dart';
import 'data/db/app_database.dart';
import 'data/db/daos/category_dao.dart';
import 'data/db/daos/supplier_dao.dart';
import 'data/db/daos/user_dao.dart';
import 'data/db/daos/invoice_dao.dart'; // New import
import 'package:mobile_app/screens/splash_screen.dart'; // Import SplashScreen
import 'package:google_fonts/google_fonts.dart';

import 'data/data_scanned_database.dart'; // Import GoogleFonts

// New imports for the screens
import 'package:mobile_app/screens/suppliers_screen.dart';
import 'package:mobile_app/screens/categories_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('scanned_invoices');
  await Hive.openBox('statistics');
  final apiClient = ApiClient(baseUrl: "https://qrcode-scanner.ai-business-dev.tech/wp-json/v2");
  final AppDatabase db = AppDatabase();   // Drift DB
  runApp(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: apiClient),
          Provider<CategoryApiRepository>.value(value: CategoryApiRepository(apiClient)),
          Provider<SupplierApiRepository>.value(value: SupplierApiRepository(apiClient)),
          Provider<InvoiceApiRepository>.value(value: InvoiceApiRepository(apiClient: apiClient)),
          Provider<AppDatabase>.value(value: db),
          Provider(create: (_) => CategoryDao(db)),
          Provider(create: (_) => SupplierDao(db)),
          Provider(create: (_) => UserDao(db)),
          Provider<AuthService>(
            create: (context) => AuthService(
              baseUrl: "https://qrcode-scanner.ai-business-dev.tech/wp-json",
              userDao: context.read<UserDao>(),
            ),
          ),
          Provider<CategoryService>(
            create: (context) => CategoryService(
              apiRepo: context.read<CategoryApiRepository>(),
              categoryDao: context.read<CategoryDao>(),
            ),
          ),
          Provider<SupplierService>(
            create: (context) => SupplierService(
              apiRepo: context.read<SupplierApiRepository>(),
              supplierDao: context.read<SupplierDao>(),
            ),
          ),
          Provider<InvoiceService>(
            create: (context) => InvoiceService(
              apiRepo: context.read<InvoiceApiRepository>(),
            ),
          ),
          ChangeNotifierProvider(create: (_) => HiveProvider()),
        ],
        child: const MyApp(),
      ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(
        brightness: Brightness.light,
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const SplashScreen(), // Set SplashScreen as the initial home
      routes: {
        '/login': (context) => const LoginScreen(), // The actual login screen
        '/signup': (context) => const SignupScreen(),
        '/reset-password': (context) => const ResetPasswordScreen(),
        '/otp': (context) => const OtpVerificationScreen(),
        '/home': (context) => const TabLayout(currentTab: '/list'),
      },
    );
  }
}
