import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/supplier_service.dart';
import '../data/data_scanned_database.dart';
import '../schema/supplier.dart';
import 'stats_per_supplier_screen.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  List<Supplier> _suppliers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSuppliers();
  }

  Future<void> _fetchSuppliers() async {
    try {
      final service = Provider.of<SupplierService>(context, listen: false);
      final list = await service.getSuppliers();
      if (mounted) {
        setState(() {
          _suppliers = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching suppliers: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  double _calculateTotalForSupplier(String supplierName, Map<dynamic, dynamic> hiveData) {
    double total = 0;
    hiveData.forEach((key, value) {
      // Assuming 'supplier' key in Hive data holds the supplier name
      if (value['supplier'] == supplierName) {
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
      appBar: AppBar(title: const Text('Suppliers List')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _suppliers.isEmpty
              ? const Center(child: Text("No suppliers found."))
              : ListView.separated(
                  itemCount: _suppliers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final supplier = _suppliers[index];
                    final total = _calculateTotalForSupplier(supplier.name, hiveData);
                    
                    return ListTile(
                      title: Text(
                        supplier.name,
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
                            builder: (context) => StatsPerSupplierScreen(
                              supplierId: supplier.id ?? 0,
                              supplierName: supplier.name,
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
