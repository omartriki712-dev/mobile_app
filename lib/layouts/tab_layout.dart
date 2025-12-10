import 'package:flutter/material.dart';
import '../screens/categories_screen.dart';
import '../screens/statistics_screen.dart';
import '../screens/form_screen.dart';
import '../screens/list_scanned_data_screen.dart';
import '../screens/scan_screen.dart';
import '../screens/suppliers_screen.dart';

class TabLayout extends StatefulWidget {
  final String currentTab; // Used for initial tab selection

  const TabLayout({super.key, required this.currentTab});

  @override
  State<TabLayout> createState() => _TabLayoutState();
}

class _TabLayoutState extends State<TabLayout> {
  int _currentIndex = 0;

  static const List<String> _tabRoutes = [
    '/scan',
    '/list',
    '/form',
    '/categories',
    '/suppliers',
    '/statistics',
  ];

  static const List<String> _tabTitles = [
    'Scan',
    'Expenses',
    'Form to add data',
    'Categories',
    'Suppliers',
    'Statistics',
  ];

  static const List<Widget> _tabScreens = [
    ScanScreen(),
    ListScannedData(),
    FormScreen(),
    CategoriesScreen(),
    SuppliersScreen(),
    StatisticsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Set initial tab based on the currentTab passed to the widget
    final initialIndex = _tabRoutes.indexOf(widget.currentTab);
    if (initialIndex != -1) {
      _currentIndex = initialIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabScreens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (newIndex) {
          setState(() {
            _currentIndex = newIndex;
          });
        },
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Scanner',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'List Data',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Form'),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.supervised_user_circle),
            label: 'Suppliers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
        ],
      ),
    );
  }
}
