import 'package:flutter/material.dart';
import 'package:mobile_app/widgets/global_stat.dart';
import '../widgets/category_stats.dart';
import '../widgets/supplier_stats.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    // Simulate data loading
  }

  List<int> get _availableYears {
    final currentYear = DateTime.now().year;
    return List.generate(
      6,
      (index) => currentYear - 5 + index,
    ).reversed.toList();
  }

  void _onYearChanged(int? newValue) {
    if (newValue != null && newValue != _selectedYear) {
      setState(() {
        _selectedYear = newValue;
      });
      // Simulate data loading for the new year
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
          });
        }
      });
    }
  }

  Future<void> _pickYear(BuildContext context) async {
    final int? year = await showDialog<int>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Select Year'),
          children: _availableYears.map((int yearValue) {
            return SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, yearValue);
              },
              child: Text(yearValue.toString()),
            );
          }).toList(),
        );
      },
    );
    if (year != null) {
      _onYearChanged(year);
    }
  }

  Widget _buildYearPicker(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: InkWell(
        onTap: () => _pickYear(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Selected Year',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                _selectedYear.toString(),
                style: const TextStyle(fontSize: 16),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          children: [
            _buildYearPicker(context),
            Expanded(
              child: TabBarView(
                children: [
                  GlobalStats(selectedYear: _selectedYear),
                  SupplierStats(selectedYear: _selectedYear),
                  CategoryStats(selectedYear: _selectedYear),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
