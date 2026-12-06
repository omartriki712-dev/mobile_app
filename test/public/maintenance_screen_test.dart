import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/public/pages/maintenance_screen.dart';
import 'package:mobile_app/router.dart';
import 'package:mobile_app/services/maintenance_service.dart';
import 'package:provider/provider.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: child);
}

void main() {
  testWidgets('renders default maintenance title, badge, and message', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const MaintenanceScreen()));

    expect(find.text('SYSTEM MAINTENANCE'), findsOneWidget);
    expect(find.text('Under Maintenance'), findsOneWidget);
    expect(
      find.text(
        'We are already working to solve the problem.\nPlease check back shortly.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Maintenance tools icon'), findsOneWidget);
    expect(find.text('Try Again'), findsNothing);
  });

  testWidgets('renders estimated completion and status message when provided', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const MaintenanceScreen(
          estimatedCompletion: '14:30 UTC',
          statusMessage: 'Database upgrade in progress.',
        ),
      ),
    );

    expect(find.text('Estimated return: 14:30 UTC'), findsOneWidget);
    expect(find.text('Database upgrade in progress.'), findsOneWidget);
  });

  testWidgets('shows loading indicator while async onRetry is running', (
    tester,
  ) async {
    final completer = Completer<void>();
    var retryCount = 0;

    await tester.pumpWidget(
      _wrap(
        MaintenanceScreen(
          onRetry: () {
            retryCount++;
            return completer.future;
          },
        ),
      ),
    );

    expect(find.text('Try Again'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pump();

    expect(retryCount, 1);
    expect(find.text('Checking status…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets('refreshes MaintenanceService when used inside Provider', (
    tester,
  ) async {
    var maintenanceActive = true;
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({'maintenance_mode': maintenanceActive}),
        200,
      ),
    );
    final service = MaintenanceService(
      configBaseUrl: 'http://127.0.0.1:8000//api/config',
      httpClient: client,
    );
    await service.checkMaintenanceMode();

    await tester.pumpWidget(
      ChangeNotifierProvider<MaintenanceService>.value(
        value: service,
        child: MaterialApp(
          home: Consumer<MaintenanceService>(
            builder: (context, maintenance, _) {
              return maintenance.isInMaintenance
                  ? MaintenanceScreen(statusMessage: maintenance.statusMessage)
                  : const Scaffold(body: Text('Live App'));
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Under Maintenance'), findsOneWidget);
    expect(
      find.text(
        'Maintenance is still in progress. Please try again in a moment.',
      ),
      findsOneWidget,
    );

    maintenanceActive = false;
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('Live App'), findsOneWidget);
  });

  test('AppRouter maps /maintenance in auth and main routes', () {
    final authRoute = AppRouter.generateAuthRoute(
      const RouteSettings(name: '/maintenance'),
    );
    final mainRoute = AppRouter.generateMainRoute(
      const RouteSettings(name: '/maintenance'),
    );

    expect(authRoute, isA<MaterialPageRoute<dynamic>>());
    expect(mainRoute, isA<MaterialPageRoute<dynamic>>());
  });
}
