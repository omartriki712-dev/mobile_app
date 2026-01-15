import 'package:flutter/material.dart';
import 'package:mobile_app/services/invoice_service.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/schema/receipt.dart';
import 'package:mobile_app/widgets/skeletons/receipt_list_skeleton.dart';
import 'dart:developer' as developer;

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ExpensesScreenState createState() => ExpensesScreenState();
}

class ExpensesScreenState extends State<ExpensesScreen> {
  late Future<List<Receipt>> _expensesFuture;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final invoiceService = Provider.of<InvoiceService>(context, listen: false);
    setState(() {
      _expensesFuture = invoiceService.getInvoices(); // Using getInvoices for now
      developer.log('Loading expenses future: $_expensesFuture', name: 'ExpensesScreen');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadExpenses,
        child: FutureBuilder<List<Receipt>>(
          future: _expensesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ReceiptListSkeleton();
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error.toString()}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No expenses found.'));
            } else {
              final expenses = snapshot.data!;
              return ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final expense = expenses[index];
                  // Using a ListTile as a placeholder for how an expense might be displayed
                  return ListTile(
                    title: Text(expense.supplier.name),
                    subtitle: Text(expense.dateInvoice.toString()),
                    trailing: Text(expense.totalAmount.toString()),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
