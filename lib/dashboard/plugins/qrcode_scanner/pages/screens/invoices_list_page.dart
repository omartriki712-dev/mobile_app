import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/invoices_screen_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/receipt_list_skeleton.dart';
import 'package:mobile_app/shared/ui/field.dart';
import 'package:mobile_app/shared/ui/input.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/swipeable_receipt_card.dart';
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
  late final InvoicesScreenViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = InvoicesScreenViewModel(
      invoicesActions: context.read<InvoicesActions>(),
      categoriesActions: context.read<CategoriesActions>(),
      suppliersActions: context.read<SuppliersActions>(),
    );
    _viewModel.loadFilterOptions();
    _viewModel.applyFilters();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _deleteInvoice(int invoiceId) async {
    try {
      await _viewModel.deleteInvoice(invoiceId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invoice deleted')));
      await _viewModel.loadInvoices();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error deleting invoice: $error')));
    }
  }

  Future<void> _pickDateRange() async {
    final from = _viewModel.dateFrom;
    final to = _viewModel.dateTo;
    final selectedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: from == null || to == null
          ? null
          : DateTimeRange(start: from, end: to),
    );
    if (selectedRange != null) {
      _viewModel.setDateRange(selectedRange.start, selectedRange.end);
    }
  }

  String _dateRangeLabel() {
    final from = _viewModel.dateFrom;
    final to = _viewModel.dateTo;
    if (from == null || to == null) return 'Any date';
    final format = DateFormat.yMMMd();
    return '${format.format(from)} – ${format.format(to)}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        if (_viewModel.isLoading) return const ReceiptListSkeleton();

        final invoices = _viewModel.invoices;
        final emptyListItem = _viewModel.error == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No invoices found.'),
                ),
              )
            : _LoadError(
                message: 'Could not load invoices: ${_viewModel.error}',
                onRetry: _viewModel.loadInvoices,
              );
        final itemCount = invoices.isEmpty ? 2 : invoices.length + 2;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          body: RefreshIndicator(
            onRefresh: _viewModel.loadInvoices,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _InvoicesListHeader(
                    viewModel: _viewModel,
                    dateRangeLabel: _dateRangeLabel(),
                    onPickDateRange: _pickDateRange,
                    onApplyFilters: _viewModel.applyFilters,
                    onClearFilters: _viewModel.clearFilters,
                  );
                }

                if (invoices.isEmpty) return emptyListItem;

                final invoiceIndex = index - 1;
                if (invoiceIndex < invoices.length) {
                  final invoice = invoices[invoiceIndex];
                  return SwipeableReceiptCard(
                    receipt: invoice,
                    index: invoiceIndex,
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

                return _PaginationFooter(viewModel: _viewModel);
              },
            ),
          ),
        );
      },
    );
  }
}

class _InvoicesListHeader extends StatelessWidget {
  const _InvoicesListHeader({
    required this.viewModel,
    required this.dateRangeLabel,
    required this.onPickDateRange,
    required this.onApplyFilters,
    required this.onClearFilters,
  });

  final InvoicesScreenViewModel viewModel;
  final String dateRangeLabel;
  final VoidCallback onPickDateRange;
  final Future<void> Function() onApplyFilters;
  final Future<void> Function() onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invoices',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Review, filter, and manage submitted invoices.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          _InvoiceSummary(viewModel: viewModel),
          const SizedBox(height: 16),
          _InvoiceFilters(
            viewModel: viewModel,
            dateRangeLabel: dateRangeLabel,
            onPickDateRange: onPickDateRange,
            onApplyFilters: onApplyFilters,
            onClearFilters: onClearFilters,
          ),
        ],
      ),
    );
  }
}

class _InvoiceSummary extends StatelessWidget {
  const _InvoiceSummary({required this.viewModel});

  final InvoicesScreenViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 3
            : constraints.maxWidth >= 380
            ? 2
            : 1;
        final spacing = 8.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: cardWidth,
              child: _InvoiceSummaryCard(
                title: 'Total invoices',
                value: viewModel.totalInvoices.toString(),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _InvoiceSummaryCard(
                title: viewModel.hasServerAmountTotals
                    ? 'Total amount'
                    : 'Loaded amount',
                value: _formatCurrency(
                  viewModel.totalAmount,
                  viewModel.currency,
                ),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _InvoiceSummaryCard(
                title: viewModel.hasServerAmountTotals
                    ? 'Net amount'
                    : 'Loaded net amount',
                value: _formatCurrency(viewModel.netAmount, viewModel.currency),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(double amount, String? currency) {
    if (currency == null) return 'Select a currency';
    final value = NumberFormat('#,##0.00').format(amount);
    return '$value $currency';
  }
}

class _InvoiceSummaryCard extends StatelessWidget {
  const _InvoiceSummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceFilters extends StatelessWidget {
  const _InvoiceFilters({
    required this.viewModel,
    required this.dateRangeLabel,
    required this.onPickDateRange,
    required this.onApplyFilters,
    required this.onClearFilters,
  });

  final InvoicesScreenViewModel viewModel;
  final String dateRangeLabel;
  final VoidCallback onPickDateRange;
  final Future<void> Function() onApplyFilters;
  final Future<void> Function() onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fieldWidth = constraints.maxWidth >= 720
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    SizedBox(
                      width: fieldWidth,
                      child: Field(
                        label: 'Invoice date',
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: onPickDateRange,
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(
                              dateRangeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: Field(
                        label: 'Category',
                        child: DropdownButtonFormField<int?>(
                          initialValue: viewModel.categoryId,
                          isExpanded: true,
                          decoration: inputDecoration(),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All categories'),
                            ),
                            for (final category in viewModel.categories)
                              if (category.id != null)
                                DropdownMenuItem<int?>(
                                  value: category.id,
                                  child: Text(
                                    category.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                          ],
                          onChanged: viewModel.setCategoryId,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: Field(
                        label: 'Supplier',
                        child: DropdownButtonFormField<int?>(
                          initialValue: viewModel.supplierId,
                          isExpanded: true,
                          decoration: inputDecoration(),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All suppliers'),
                            ),
                            for (final supplier in viewModel.suppliers)
                              if (supplier.id != null)
                                DropdownMenuItem<int?>(
                                  value: supplier.id,
                                  child: Text(
                                    supplier.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                          ],
                          onChanged: viewModel.setSupplierId,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: Field(
                        label: 'Currency',
                        child: DropdownButtonFormField<String?>(
                          initialValue: viewModel.currency,
                          isExpanded: true,
                          decoration: inputDecoration(),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('All currencies'),
                            ),
                            for (final currency
                                in InvoicesScreenViewModel.currencies)
                              DropdownMenuItem<String?>(
                                value: currency,
                                child: Text(currency),
                              ),
                          ],
                          onChanged: viewModel.setCurrency,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: fieldWidth,
                      child: Field(
                        label: 'Page size',
                        child: DropdownButtonFormField<int>(
                          initialValue: viewModel.pageSize,
                          isExpanded: true,
                          decoration: inputDecoration(),
                          items: [
                            for (final pageSize
                                in InvoicesScreenViewModel.pageSizes)
                              DropdownMenuItem<int>(
                                value: pageSize,
                                child: Text('$pageSize per page'),
                              ),
                          ],
                          onChanged: viewModel.changePageSize,
                        ),
                      ),
                    ),
                  ],
                ),
                if (viewModel.isLoadingFilterOptions)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(),
                  ),
                if (viewModel.filterOptionsError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Some filter options could not be loaded: '
                      '${viewModel.filterOptionsError}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () => onApplyFilters(),
                      icon: const Icon(Icons.filter_list_rounded),
                      label: const Text('Apply filters'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => onClearFilters(),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.viewModel});

  final InvoicesScreenViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (viewModel.error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Could not load more invoices: ${viewModel.error}'),
            TextButton(
              onPressed: () => viewModel.loadInvoices(loadMore: true),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (!viewModel.hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('No more invoices.')),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: OutlinedButton(
          onPressed: () => viewModel.loadInvoices(loadMore: true),
          child: const Text('Display more'),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
