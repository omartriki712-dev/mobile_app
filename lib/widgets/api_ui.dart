import 'package:material_ui/material_ui.dart';

class ApiUI {
  static GlobalKey<NavigatorState>? navigatorKey;

  static void showMessage(String message) {
    final context = navigatorKey?.currentContext;
    if (context == null) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static void redirectToLogin() {
    final context = navigatorKey?.currentContext;
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'You re logged out from a device wait until we redirect you to login page',
        ),
      ),
    );

    navigatorKey?.currentState?.pushNamedAndRemoveUntil('/login', (r) => false);
  }
}
