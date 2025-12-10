import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/category_service.dart';
import '../data/data_scanned_database.dart';
import '../schema/category.dart';
import 'stats_per_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final service = Provider.of<CategoryService>(context, listen: false);
      final list = await service.getCategories();
      if (mounted) {
        setState(() {
          _categories = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  double _calculateTotalForCategory(String categoryName, Map<dynamic, dynamic> hiveData) {
    double total = 0;
    hiveData.forEach((key, value) {
      // Assuming 'category' key in Hive data holds the category name
      if (value['category'] == categoryName) {
        total += (value['total'] as num?)?.toDouble() ?? 0.0;
      }
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final hiveProvider = Provider.of<HiveProvider>(context);
    final hiveData = hiveProvider.getAllData();

    return Scaffold(
      appBar: AppBar(title: const Text('Categories List')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? const Center(child: Text("No categories found."))
              : ListView.separated(
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final total = _calculateTotalForCategory(category.name, hiveData);
                    return ListTile(
                      title: Text(
                        category.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                          fontSize: 16,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StatsPerCategoryScreen(
                              categoryId: category.id ?? 0,
                              categoryName: category.name,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
