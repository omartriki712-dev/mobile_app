import 'package:flutter/material.dart';
import 'package:mobile_app/screens/category_stats.dart';
import 'package:mobile_app/screens/supplier_stats.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedYear = DateTime.now().year;

  // Generate a list of years, e.g., last 5 years + next year
  List<int> get _availableYears {
    final currentYear = DateTime.now().year;
    return List.generate(6, (index) => currentYear - 4 + index).reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistics'),
          actions: [
            // Year Picker Dropdown
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: DropdownButton<int>(
                value: _selectedYear,
                dropdownColor: Theme.of(context).primaryColor,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                underline: const SizedBox(), // Hide default underline
                style: const TextStyle(color: Colors.white, fontSize: 16),
                onChanged: (int? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedYear = newValue;
                    });
                  }
                },
                items: _availableYears.map<DropdownMenuItem<int>>((int year) {
                  return DropdownMenuItem<int>(
                    value: year,
                    child: Text(
                      year.toString(),
                      style: const TextStyle(
                          color: Colors.black), // Text color inside dropdown
                    ),
                  );
                }).toList(),
                selectedItemBuilder: (BuildContext context) {
                  return _availableYears.map<Widget>((int year) {
                    return Center(
                      child: Text(
                        year.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Suppliers'),
              Tab(text: 'Categories'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SupplierStats(selectedYear: _selectedYear),
            CategoryStats(selectedYear: _selectedYear),
          ],
        ),
      ),
    );
  }
}
