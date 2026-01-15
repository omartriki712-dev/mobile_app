import 'package:flutter/material.dart';
import 'package:mobile_app/services/navigator_service.dart';
import 'package:mobile_app/widgets/custom_app_bar.dart';
import 'package:mobile_app/widgets/drawer_navigation.dart';
import 'package:mobile_app/widgets/tab_navigation.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  String _currentPageTitle = 'Expenses'; // Default title

  final List<String> _initialTabRoutes = [
    '/expenses',
    '/invoices',
    '/form',
    '/statistics',
    '/profile',
  ];

  final Map<int, String> _tabTitles = {
    0: 'Expenses',
    1: 'Invoices',
    2: 'Form',
    3: 'Statistics',
    4: 'Profile',
  };

  final Map<String, String> _routeTitles = {
    '/vat': 'VAT Rate',
    '/categories': 'Categories',
    '/suppliers': 'Suppliers',
    '/leaderboard': 'Leaderboard',
  };

  // Callback to update the UI when navigation changes
  void _onNavigationChange(Route<dynamic>? route) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        String title = _getTitleForIndex(_currentIndex);
        String? routeName;

        if (route != null && route.settings.name != null) {
          routeName = route.settings.name;
          title = _getTitleForRoute(routeName!);
        }

        if (_currentPageTitle != title) {
          setState(() {
            _currentPageTitle = title;
          });
        }
      }
    });
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) {
      NavigatorService.tabNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _currentIndex = index;
        _currentPageTitle = _getTitleForIndex(index);
      });
      NavigatorService.tabNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        _initialTabRoutes[index],
        (route) => false,
      );
    }
  }

  void _onDrawerNavigate(String routeName) {
    Navigator.of(context).pop(); // Close drawer
    NavigatorService.tabNavigatorKey.currentState?.pushNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: _currentPageTitle,
        showBackButton: false, // Always false to hide the back arrow
      ),
      drawer: DrawerNavigation(
        onHomeTapped: _onTabTapped,
        onNavigate: _onDrawerNavigate,
      ),
      body: TabNavigation(
        navigatorKey: NavigatorService.tabNavigatorKey,
        initialRoute: _initialTabRoutes[_currentIndex],
        onNavigationChange: _onNavigationChange,      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/scan'),
        child: const Icon(Icons.camera_alt),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Expenses'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Invoices'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Form'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Statistics'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  String _getTitleForIndex(int index) {
    return _tabTitles[index] ?? 'Home';
  }

  String _getTitleForRoute(String routeName) {
    return _routeTitles[routeName] ?? _getTitleForIndex(_currentIndex);
  }
}
