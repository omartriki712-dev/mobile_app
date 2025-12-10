import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/data_scanned_database.dart';

class StatsPerSupplierScreen extends StatelessWidget {
  final int supplierId;
  final String supplierName;

  const StatsPerSupplierScreen({
    super.key,
    required this.supplierId,
    required this.supplierName,
  });

  @override
  Widget build(BuildContext context) {
    final hiveProvider = Provider.of<HiveProvider>(context);
    final allData = hiveProvider.getAllData();
    
    // Filter transactions for this supplier
    final transactions = allData.entries.where((e) {
      return e.value['supplier'] == supplierName;
    }).toList();

    // Calculate total
    double total = 0;
    for (var t in transactions) {
      final val = t.value['total'];
      if (val != null) {
        total += double.tryParse(val.toString()) ?? 0.0;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(supplierName),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor,
                ),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  "Total Expenses",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  "\$${total.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "${transactions.length} Transactions",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text("No transactions found for this supplier."))
                : ListView.separated(
                    itemCount: transactions.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = transactions[index].value;
                      final date = item['date'] ?? 'Unknown Date';
                      final amount = item['total'] ?? '0.00';
                      final category = item['category'] ?? 'Uncategorized';
                      
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                          child: Icon(Icons.receipt, color: Theme.of(context).primaryColor),
                        ),
                        title: Text(category),
                        subtitle: Text(date),
                        trailing: Text(
                          "\$$amount",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
