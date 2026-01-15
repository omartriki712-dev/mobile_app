import 'package:flutter/material.dart';
import 'package:mobile_app/services/invoice_service.dart';
import 'package:provider/provider.dart';
import 'package:mobile_app/schema/receipt.dart';
import 'package:mobile_app/widgets/skeletons/receipt_list_skeleton.dart';
import 'package:mobile_app/widgets/swipeable_receipt_card.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  InvoicesScreenState createState() => InvoicesScreenState();
}

class InvoicesScreenState extends State<InvoicesScreen> {
  late Future<List<Receipt>> _invoicesFuture;
  late InvoiceService _invoiceService;

  @override
  void initState() {
    super.initState();
    _invoiceService = Provider.of<InvoiceService>(context, listen: false);
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() {
      _invoicesFuture = _invoiceService.getInvoices();
    });
  }

  void _deleteInvoice(int invoiceId) {
    _invoiceService.deleteInvoice(invoiceId).then((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice deleted')),
      );
      _loadInvoices();
    }).catchError((error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting invoice: $error')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadInvoices,
        child: FutureBuilder<List<Receipt>>(
          future: _invoicesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ReceiptListSkeleton();
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error.toString()}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No invoices found.'));
            } else {
              final invoices = snapshot.data!;
              return ListView.builder(
                itemCount: invoices.length,
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  return SwipeableReceiptCard(
                    receipt: invoice,
                    index: index,
                    onDelete: () {
                      _deleteInvoice(invoice.id!);
                    },
                    onTap: () {},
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
