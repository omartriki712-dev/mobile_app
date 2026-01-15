import 'package:flutter/material.dart';

class DrawerNavigation extends StatelessWidget {
  final Function(int) onHomeTapped;
  final Function(String) onNavigate; // Callback for navigation

  const DrawerNavigation({super.key, required this.onHomeTapped, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              onHomeTapped(0); // Tell AppShell to switch to the home tab
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt),
            title: const Text('VAT Report'),
            onTap: () => onNavigate('/vat'), // Use the callback
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Categories'),
            onTap: () => onNavigate('/categories'), // Use the callback
          ),
          ListTile(
            leading: const Icon(Icons.store),
            title: const Text('Suppliers'),
            onTap: () => onNavigate('/suppliers'), // Use the callback
          ),
          ListTile(
            leading: const Icon(Icons.leaderboard),
            title: const Text('Leaderboard'),
            onTap: () => onNavigate('/leaderboard'), // Use the callback
          ),
        ],
      ),
    );
  }
}
