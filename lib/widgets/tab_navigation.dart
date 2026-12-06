import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/router/secured_router.dart';

// A more robust observer that passes the route object itself.
class TabNavigatorObserver extends NavigatorObserver {
  final Function(Route<dynamic>?) onNavigationChange;

  TabNavigatorObserver({required this.onNavigationChange});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onNavigationChange(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onNavigationChange(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    onNavigationChange(newRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onNavigationChange(previousRoute);
  }
}

class TabNavigation extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final String initialRoute;
  final Function(Route<dynamic>?) onNavigationChange;

  const TabNavigation({
    super.key,
    required this.navigatorKey,
    required this.initialRoute,
    required this.onNavigationChange,
  });

  @override
  Widget build(BuildContext context) {
    final navigatorObserver = TabNavigatorObserver(
      onNavigationChange: onNavigationChange,
    );

    return Navigator(
      key: navigatorKey,
      initialRoute: initialRoute,
      onGenerateRoute: SecuredRouter.generateTabRoute,
      observers: [navigatorObserver],
    );
  }
}
