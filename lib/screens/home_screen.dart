import 'package:flutter/material.dart';
import 'package:mobile_app/screens/auth/profile_screen.dart';
import 'package:mobile_app/screens/expenses_screen.dart';
import 'package:mobile_app/screens/form_screen.dart';
import 'package:mobile_app/screens/invoices_screen.dart';
import 'package:mobile_app/screens/scan_screen.dart';
import 'package:mobile_app/screens/statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _title = 'Home';

  final List<Widget> _screens = [
    const ExpensesScreen(),
    const InvoicesScreen(),
    const FormScreen(),
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  void _navigateFromDrawer(String routeName) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, routeName);
  }

  void _goHome() {
    Navigator.pop(context); // Close drawer
    setState(() {
      _currentIndex = 0;
      _title = 'Expenses';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: _goHome,
            ),
            ListTile(
              leading: const Icon(Icons.receipt),
              title: const Text('VAT Report'),
              onTap: () => _navigateFromDrawer('/vat-report'),
            ),
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Expenses'),
              onTap: () => _navigateFromDrawer('/expenses'),
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categories'),
              onTap: () => _navigateFromDrawer('/categories'),
            ),
            ListTile(
              leading: const Icon(Icons.store),
              title: const Text('Suppliers'),
              onTap: () => _navigateFromDrawer('/suppliers'),
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text('Leaderboard'),
              onTap: () => _navigateFromDrawer('/leaderboard'),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('VAT'),
              onTap: () => _navigateFromDrawer('/vat'),
            ),
          ],
        ),
      ),
      body: _screens[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ScanScreen()));
        },
        child: const Icon(Icons.camera_alt),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            switch (index) {
              case 0:
                _title = 'Expenses';
                break;
              case 1:
                _title = 'Invoices';
                break;
              case 2:
                _title = 'Form';
                break;
              case 3:
                _title = 'Statistics';
                break;
              case 4:
                _title = 'Profile';
                break;
            }
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.money),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt),
            label: 'Invoices',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box),
            label: 'Form',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
