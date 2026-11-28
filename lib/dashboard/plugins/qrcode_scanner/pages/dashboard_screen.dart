import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/layouts/dashboard_layout.dart';
import 'package:mobile_app/services/navigator_service.dart';
import 'package:mobile_app/widgets/tab_navigation.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String _title = 'Overview';
  String _currentRoute = '/expenses';
  bool _sidebarCollapsed = false;
  bool _showEmployerTools = false;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final authService = context.read<AuthService>();
    var role = await authService.getRole();
    if (role == null || role.isEmpty) {
      final profile = await authService.getProfile();
      role = profile['role']?.toString();
    }
    if (!mounted) return;
    setState(() => _showEmployerTools = role?.toLowerCase() == 'employer');
  }

  void _navigate(String routeName) {
    if (routeName == '/dashboard/scan') {
      Navigator.of(context).pushNamed(routeName);
      return;
    }
    final tabIndex = DashboardLayout.tabs.indexWhere(
      (tab) => tab.route == routeName,
    );
    if (tabIndex >= 0) {
      _selectTab(tabIndex);
      return;
    }
    NavigatorService.tabNavigatorKey.currentState?.pushNamed(routeName);
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
      _currentRoute = DashboardLayout.tabs[index].route;
      _title = DashboardLayout.tabs[index].label;
    });
    NavigatorService.tabNavigatorKey.currentState?.pushNamedAndRemoveUntil(
      DashboardLayout.tabs[index].route,
      (route) => false,
    );
  }

  void _onNavigationChange(Route<dynamic>? route) {
    final routeName = route?.settings.name;
    if (routeName == null) return;
    final title = DashboardLayout.titles[routeName] ?? 'Dashboard';
    final tabIndex = DashboardLayout.tabs.indexWhere(
      (tab) => tab.route == routeName,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _currentRoute = routeName;
        _title = title;
        if (tabIndex >= 0) _selectedIndex = tabIndex;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return DashboardLayout(
      title: _title,
      currentRoute: _currentRoute,
      sidebarCollapsed: _sidebarCollapsed,
      showEmployerTools: _showEmployerTools,
      onNavigate: _navigate,
      onToggleSidebar: () =>
          setState(() => _sidebarCollapsed = !_sidebarCollapsed),
      content: TabNavigation(
        navigatorKey: NavigatorService.tabNavigatorKey,
        initialRoute: DashboardLayout.tabs[_selectedIndex].route,
        onNavigationChange: _onNavigationChange,
      ),
    );
  }
}
