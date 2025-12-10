import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/schema/receipt.dart';
import 'package:mobile_app/widgets/receipt_list_skeleton.dart';
import 'package:provider/provider.dart';
import '../../widgets/swipeable_receipt_card.dart';
import '../services/invoice_service.dart';

// Main screen for tabs
class ListScannedData extends StatefulWidget {
  const ListScannedData({super.key});

  @override
  State<ListScannedData> createState() => _ListScannedDataState();
}

class _ListScannedDataState extends State<ListScannedData>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Expenses',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black),
            onPressed: () {
              Navigator.of(context).pushNamed('/form');
            },
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey[600],
          indicatorSize: TabBarIndicatorSize.label,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Theme.of(context).primaryColor.withOpacity(0.1),
          ),
          tabs: const [
            Tab(text: 'All Files'),
            Tab(text: 'Expenses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _AllFilesTab(), // Now a StatefulWidget
          _ExpensesTab(), // Now a StatefulWidget
        ],
      ),
    );
  }
}

// All Files Tab Widget
class _AllFilesTab extends StatefulWidget {
  const _AllFilesTab({super.key});

  @override
  State<_AllFilesTab> createState() => _AllFilesTabState();
}

class _AllFilesTabState extends State<_AllFilesTab> {
  bool _isLoading = true;
  List<Receipt> _receipts = [];

  String _searchQuery = '';
  final List<String> _selectedSuppliers = [];
  final List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final invoiceService = Provider.of<InvoiceService>(context, listen: false);

      final fetchedReceipts = await invoiceService.getInvoices();

      if (mounted) {
        setState(() {
          _receipts = fetchedReceipts;
          _isLoading = false;
        });
      }
    } catch (e) {
      developer.log('Error loading All Files data', name: '_AllFilesTab', error: e);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmAndDelete(int id) async {
    final bool confirm = await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirm Delete'),
              content: const Text('Are you sure you want to delete this invoice?'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false; // In case dialog is dismissed without selection

    if (confirm) {
      try {
        final invoiceService = Provider.of<InvoiceService>(context, listen: false);
        await invoiceService.deleteInvoice(id);
        // Refresh the list after deletion
        _loadData();
      } catch (e) {
        developer.log('Error deleting invoice', name: '_AllFilesTab', error: e);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete invoice.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    final filteredReceipts = _receipts.where((receipt) {
      final searchLower = _searchQuery.toLowerCase();

      final searchMatch =
          _searchQuery.isEmpty ||
          receipt.supplier.name.toLowerCase().contains(searchLower) ||
          receipt.category.name.toLowerCase().contains(searchLower) ||
          (receipt.notes?.toLowerCase().contains(searchLower) ?? false);

      final supplierMatch =
          _selectedSuppliers.isEmpty || _selectedSuppliers.contains(receipt.supplier.name);
      final categoryMatch =
          _selectedCategories.isEmpty || _selectedCategories.contains(receipt.category.name);

      return searchMatch && supplierMatch && categoryMatch;
    }).toList();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: const Color(0xFFF7F8FA),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                /*
                Expanded(
                  child: TextField(
                    onChanged: (query) => setState(() => _searchQuery = query),
                    decoration: InputDecoration(
                      hintText: 'Search by supplier, category, notes...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 20),
                    ),
                  ),
                ),
                */
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.filter_list_alt, color: Colors.deepPurple),
                  tooltip: 'Filter',
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const ReceiptListSkeleton()
                : (filteredReceipts.isEmpty
                    ? const Center(child: Text("No matching files found."))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredReceipts.length,
                        itemBuilder: (context, index) {
                          final receipt = filteredReceipts[index];
                          final receiptId = receipt.id ?? index; // Use a stable ID for key
                          return SwipeableReceiptCard(
                            key: ValueKey(receiptId), // Use ValueKey for efficient list updates
                            receipt: receipt,
                            index: index,
                            onDelete: () => _confirmAndDelete(receiptId),
                            onTap: () {
                              Navigator.of(context).pushNamed('/form', arguments: {
                                "id": receiptId, // Pass the identified ID
                                "controlInvoiceNumber": receipt.controlledInvoiceNumber,
                                "traderSystemInvoiceNumber": receipt.traderSystemInvoiceNumber,
                                "date": DateFormat('yyyy/MM/dd').format(receipt.dateInvoice),
                                "supplier": receipt.supplier.name,
                                "netAmount": receipt.netAmount.toString(),
                                "currency": receipt.currency,
                                "vatRate": receipt.vatRate.toString(),
                                "total": receipt.totalAmount.toString(),
                                "category": receipt.category.name,
                                "paymentMethod": receipt.mPesaReference,
                                "notes": receipt.notes,
                                "tva": receipt.vatRate.toString(),
                              });
                            },
                          );
                        },
                      )),
          ),
        ],
      ),
    );
  }
}

// Expenses Tab Widget
class _ExpensesTab extends StatefulWidget {
  const _ExpensesTab({super.key});

  @override
  State<_ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<_ExpensesTab> {
  bool _isLoading = true;
  List<Receipt> _receipts = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final invoiceService = Provider.of<InvoiceService>(context, listen: false);
      final fetchedReceipts = await invoiceService.getInvoices();

      if (mounted) {
        setState(() {
          // For Expenses tab, you might want to further filter if 'expenses' means something specific
          // For now, it shows all fetched receipts, similar to All Files.
          _receipts = fetchedReceipts;
          _isLoading = false;
        });
      }
    } catch (e) {
      developer.log('Error loading Expenses data', name: '_ExpensesTab', error: e);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : (_receipts.isEmpty
            ? const Center(child: Text("No expenses to show."))
            : ListView.separated(
                padding: const EdgeInsets.all(16.0),
                itemCount: _receipts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final receipt = _receipts[index];
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 1,
                    shadowColor: Colors.black.withOpacity(0.1),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.of(context).pushNamed('/form', arguments: {
                          "id": receipt.controlledInvoiceNumber,
                          "controlInvoiceNumber": receipt.controlledInvoiceNumber?.toString(),
                          "traderSystemInvoiceNumber": receipt.traderSystemInvoiceNumber?.toString(),
                          "date": DateFormat('yyyy/MM/dd').format(receipt.dateInvoice),
                          "supplier": receipt.supplier.name,
                          "netAmount": receipt.netAmount.toString(),
                          "currency": receipt.currency,
                          "vatRate": receipt.vatRate.toString(),
                          "total": receipt.totalAmount.toString(),
                          "category": receipt.category.name,
                          "paymentMethod": receipt.mPesaReference,
                          "notes": receipt.notes,
                          "tva": receipt.vatRate.toString(),
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('yyyy-MM-dd').format(receipt.dateInvoice),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Supplier: ${receipt.supplier.name}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${receipt.currency == 'Kenyan Shillings (KES)' ? 'KES' : '\$'} ${receipt.totalAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ));
  }
}
