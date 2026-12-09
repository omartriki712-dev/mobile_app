import 'package:flutter/foundation.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';

class DashboardLayoutViewModel extends ChangeNotifier {
  DashboardLayoutViewModel({
    required AuthService authService,
    required List<String> tabRoutes,
    required Map<String, String> routeTitles,
  }) : _authService = authService,
       _tabRoutes = List.unmodifiable(tabRoutes),
       _routeTitles = Map.unmodifiable(routeTitles);

  final AuthService _authService;
  final List<String> _tabRoutes;
  final Map<String, String> _routeTitles;

  int _selectedIndex = 0;
  String _title = 'Overview';
  String _currentRoute = '/dashboard/plugins/qrcode-scanner/overview';
  bool _sidebarCollapsed = false;
  bool _showEmployerTools = false;
  bool _disposed = false;

  int get selectedIndex => _selectedIndex;
  String get title => _title;
  String get currentRoute => _currentRoute;
  bool get sidebarCollapsed => _sidebarCollapsed;
  bool get showEmployerTools => _showEmployerTools;

  Future<void> loadUserRole() async {
    var role = await _authService.getRole();
    if (role == null || role.isEmpty) {
      final profile = await _authService.getProfile();
      role = profile['role']?.toString();
    }
    if (_disposed) return;
    _showEmployerTools = role?.toLowerCase() == 'employer';
    notifyListeners();
  }

  String? selectTab(int index) {
    if (index < 0 || index >= _tabRoutes.length) return null;
    _selectedIndex = index;
    _currentRoute = _tabRoutes[index];
    _title = _routeTitles[_currentRoute] ?? 'Dashboard';
    notifyListeners();
    return _currentRoute;
  }

  void updateNavigation(String routeName) {
    _currentRoute = routeName;
    _title = _routeTitles[routeName] ?? 'Dashboard';
    final tabIndex = _tabRoutes.indexOf(routeName);
    if (tabIndex >= 0) _selectedIndex = tabIndex;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarCollapsed = !_sidebarCollapsed;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
