import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/invoice_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/receipt_list_skeleton.dart';
import 'package:mobile_app/widgets/swipeable_receipt_card.dart';
import 'package:provider/provider.dart';

class InvoicesListPage extends StatefulWidget {
  const InvoicesListPage({
    super.key,
    required this.editRoute,
    this.showEmployee = false,
  });

  final String editRoute;
  final bool showEmployee;

  @override
  State<InvoicesListPage> createState() => _InvoicesListPageState();
}

class _InvoicesListPageState extends State<InvoicesListPage> {
  static const int _pageSize = 10;

  late InvoicesActions _invoiceService;
  final List<Receipt> _invoices = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _invoiceService = context.read<InvoicesActions>();
    _loadInvoices();
  }

  Future<void> _loadInvoices({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoading || _isLoadingMore || !_hasMore) return;
      setState(() {
        _isLoadingMore = true;
        _error = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isLoadingMore = false;
        _currentPage = 0;
        _hasMore = true;
        _error = null;
        _invoices.clear();
      });
    }

    final requestedPage = loadMore ? _currentPage + 1 : 1;
    try {
      final InvoicePage result = await _invoiceService.getInvoices(
        currentPage: requestedPage,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _invoices.addAll(result.items);
        _currentPage = result.currentPage;
        _hasMore = result.hasMore;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _deleteInvoice(int invoiceId) async {
    try {
      await _invoiceService.deleteInvoice(invoiceId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invoice deleted')));
      await _loadInvoices();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error deleting invoice: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const ReceiptListSkeleton();

    if (_invoices.isEmpty && _error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading invoices: $_error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadInvoices,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadInvoices,
        child: _invoices.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('No invoices found.')),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _invoices.length + 1,
                itemBuilder: (context, index) {
                  if (index < _invoices.length) {
                    final invoice = _invoices[index];
                    return SwipeableReceiptCard(
                      receipt: invoice,
                      index: index,
                      showEmployee: widget.showEmployee,
                      onDelete: () {
                        final id = invoice.id;
                        if (id == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Cannot delete invoice without an ID.',
                              ),
                            ),
                          );
                          return;
                        }
                        _deleteInvoice(id);
                      },
                      onEdit: () {
                        Navigator.of(context).pushNamed(
                          widget.editRoute,
                          arguments: invoice.toJson(),
                        );
                      },
                    );
                  }
                  if (_isLoadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (_error != null) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Could not load more invoices: $_error'),
                          TextButton(
                            onPressed: () => _loadInvoices(loadMore: true),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (!_hasMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('No more invoices.')),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: OutlinedButton(
                        onPressed: () => _loadInvoices(loadMore: true),
                        child: const Text('Display more'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
