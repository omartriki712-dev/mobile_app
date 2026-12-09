import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/view_models/vat_rate_analysis_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

const Color _vatBlue = Color(0xFF0866F5);
const Color _vatSoftBlue = Color(0xFFEFF5FF);
const Color _vatInk = Color(0xFF172B4D);
const Color _vatMuted = Color(0xFF62748A);
const Color _vatCanvas = Color(0xFFF7F9FC);
const Color _vatBorder = Color(0xFFE8EDF2);

class VatRateAnalysisPage extends StatefulWidget {
  const VatRateAnalysisPage({
    super.key,
    this.showEmployeeFilter = false,
  });

  final bool showEmployeeFilter;

  @override
  State<VatRateAnalysisPage> createState() => _VatRateAnalysisPageState();
}

class _VatRateAnalysisPageState extends State<VatRateAnalysisPage> {
  late final VatRateAnalysisViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VatRateAnalysisViewModel(
      authService: context.read<AuthService>(),
      invoicesActions: context.read<InvoicesActions>(),
      categoriesActions: context.read<CategoriesActions>(),
      suppliersActions: context.read<SuppliersActions>(),
      employeesActions: context.read<EmployeesActions>(),
      showEmployeeFilter: widget.showEmployeeFilter,
    );
    _viewModel.loadData();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openFilterPopup() async {
    final years = _viewModel.availableYears();
    final updated = await showDialog<VatRateFilters>(
      context: context,
      builder: (dialogContext) => _VatFilterPopup(
        initialFilters: _viewModel.filters,
        years: years,
        showEmployeeField: _viewModel.canFilterByEmployee,
        employees: _viewModel.employees,
        categories: _viewModel.categories,
        suppliers: _viewModel.suppliers,
      ),
    );
    if (updated != null && mounted) {
      _viewModel.setFilters(updated);
    }
  }

  String _formatCurrency(double value) => '${value.toStringAsFixed(2)} \$';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) => Container(
      color: _vatCanvas,
      child: RefreshIndicator(
        color: _vatBlue,
        onRefresh: _viewModel.loadData,
        child: _viewModel.isLoading
            ? const _VatRateSkeleton()
            : LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final isWide = width >= 760;
                  final horizontalPadding = isWide ? 24.0 : 16.0;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      20,
                      horizontalPadding,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(isWide),
                        const SizedBox(height: 14),
                        _buildActiveFiltersStrip(),
                        if (_viewModel.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _ErrorBanner(
                            message: _viewModel.errorMessage!,
                            onRetry: _viewModel.loadData,
                          ),
                        ],
                        const SizedBox(height: 18),
                        _buildSummaryCards(
                          width: width - (horizontalPadding * 2),
                          effectiveVatRate: _viewModel.effectiveVatRate,
                          totalVat: _viewModel.totalVat,
                          totalNet: _viewModel.totalNet,
                        ),
                        const SizedBox(height: 18),
                        _buildBreakdownCard(
                          rows: _viewModel.periodRows,
                          hasMatchingExpenses:
                              _viewModel.filteredInvoices.isNotEmpty,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    ),
    );
  }

  Widget _buildHeader(bool isWide) {
    final subtitle = _viewModel.canFilterByEmployee
        ? 'Review the effective VAT rate calculated from expenses, filtered by employee, category, and supplier.'
        : 'Review the effective VAT rate calculated from your expenses, filtered by category and supplier.';

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VAT rate analysis',
          style: TextStyle(
            color: _vatInk,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: _vatMuted,
            fontSize: 13,
          ),
        ),
      ],
    );

    final filterCount = _viewModel.filters.activeFilterCount;
    final filterButton = ElevatedButton.icon(
      onPressed: _openFilterPopup,
      icon: const Icon(Icons.tune_rounded, size: 18),
      label: Text(
        filterCount > 0 ? 'Filter ($filterCount)' : 'Filter expenses',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: _vatBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: titleBlock),
          const SizedBox(width: 16),
          filterButton,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleBlock,
        const SizedBox(height: 12),
        filterButton,
      ],
    );
  }

  Widget _buildActiveFiltersStrip() {
    final filters = _viewModel.filters;
    final employeeLabel = _viewModel.employeeLabel(filters.employeeId);

    final chips = <Widget>[
      _FilterTag(
        label:
            'Group by: ${filters.groupBy == VatGroupBy.month ? 'Month' : 'Year'}',
      ),
      if (filters.groupBy == VatGroupBy.month)
        _FilterTag(label: 'Year: ${filters.year}'),
      if (_viewModel.canFilterByEmployee)
        _FilterTag(
          label: 'Employee: ${employeeLabel ?? 'All employees'}',
          isHighlighted: filters.employeeId != null,
        ),
      _FilterTag(
        label: 'Category: ${filters.categoryName ?? 'All categories'}',
        isHighlighted: filters.categoryName != null,
      ),
      _FilterTag(
        label: 'Supplier: ${filters.supplierName ?? 'All suppliers'}',
        isHighlighted: filters.supplierName != null,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _vatBorder),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: chips,
      ),
    );
  }

  Widget _buildSummaryCards({
    required double width,
    required double effectiveVatRate,
    required double totalVat,
    required double totalNet,
  }) {
    const double spacing = 14;
    final int columns = width >= 720 ? 3 : (width >= 460 ? 2 : 1);
    final itemWidth = columns == 1
        ? width
        : (width - (spacing * (columns - 1))) / columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        _VatSummaryCard(
          width: itemWidth,
          title: 'Effective VAT rate',
          value: '${effectiveVatRate.toStringAsFixed(2)}%',
        ),
        _VatSummaryCard(
          width: itemWidth,
          title: 'Total VAT',
          value: _formatCurrency(totalVat),
        ),
        _VatSummaryCard(
          width: itemWidth,
          title: 'Total net amount',
          value: _formatCurrency(totalNet),
        ),
      ],
    );
  }

  Widget _buildBreakdownCard({
    required List<VatPeriodTotal> rows,
    required bool hasMatchingExpenses,
  }) {
    final isMonthly = _viewModel.filters.groupBy == VatGroupBy.month;
    final cardTitle = isMonthly ? 'Expenses per month' : 'Expenses per year';
    final periodHeading = isMonthly ? 'Month' : 'Year';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _vatBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cardTitle,
            style: const TextStyle(
              color: _vatInk,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'VAT and expense totals for each selected period.',
            style: TextStyle(
              color: _vatMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, tableConstraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: tableConstraints.maxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTableHeader(periodHeading),
                      const Divider(color: _vatBorder, height: 1),
                      for (var i = 0; i < rows.length; i++) ...[
                        _buildTableRow(rows[i]),
                        if (i < rows.length - 1 || !hasMatchingExpenses)
                          const Divider(color: Color(0xFFF0F3F7), height: 1),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          if (!hasMatchingExpenses) ...[
            const SizedBox(height: 14),
            const Center(
              child: Text(
                'No expenses match these filters.',
                style: TextStyle(
                  color: _vatMuted,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTableHeader(String periodHeading) {
    const headerStyle = TextStyle(
      color: _vatInk,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(periodHeading, style: headerStyle)),
          const SizedBox(
            width: 130,
            child: Text(
              'Total VAT',
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
          ),
          const SizedBox(
            width: 140,
            child: Text(
              'Total amount',
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
          ),
          const SizedBox(
            width: 130,
            child: Text(
              'Net amount',
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(VatPeriodTotal row) {
    const cellStyle = TextStyle(
      color: _vatInk,
      fontSize: 13,
      fontWeight: FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              row.label,
              style: const TextStyle(
                color: _vatInk,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            width: 130,
            child: Text(
              _formatCurrency(row.totalVat),
              textAlign: TextAlign.right,
              style: cellStyle,
            ),
          ),
          SizedBox(
            width: 140,
            child: Text(
              _formatCurrency(row.totalAmount),
              textAlign: TextAlign.right,
              style: cellStyle,
            ),
          ),
          SizedBox(
            width: 130,
            child: Text(
              _formatCurrency(row.netAmount),
              textAlign: TextAlign.right,
              style: cellStyle,
            ),
          ),
        ],
      ),
    );
  }
}

class _VatFilterPopup extends StatefulWidget {
  const _VatFilterPopup({
    required this.initialFilters,
    required this.years,
    required this.showEmployeeField,
    required this.employees,
    required this.categories,
    required this.suppliers,
  });

  final VatRateFilters initialFilters;
  final List<int> years;
  final bool showEmployeeField;
  final List<Employee> employees;
  final List<Category> categories;
  final List<Supplier> suppliers;

  @override
  State<_VatFilterPopup> createState() => _VatFilterPopupState();
}

class _VatFilterPopupState extends State<_VatFilterPopup> {
  late VatGroupBy _groupBy;
  late int _year;
  int? _employeeId;
  String? _categoryName;
  String? _supplierName;
  int _resetVersion = 0;

  @override
  void initState() {
    super.initState();
    _groupBy = widget.initialFilters.groupBy;
    _year = widget.years.contains(widget.initialFilters.year)
        ? widget.initialFilters.year
        : widget.years.first;
    _employeeId = widget.initialFilters.employeeId;
    _categoryName = widget.initialFilters.categoryName;
    _supplierName = widget.initialFilters.supplierName;
  }

  void _reset() {
    setState(() {
      _groupBy = VatGroupBy.month;
      _year = widget.years.first;
      _employeeId = null;
      _categoryName = null;
      _supplierName = null;
      _resetVersion++;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      VatRateFilters(
        groupBy: _groupBy,
        year: _year,
        employeeId: widget.showEmployeeField ? _employeeId : null,
        categoryName: _categoryName,
        supplierName: _supplierName,
      ),
    );
  }

  InputDecoration _fieldDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD5DCE4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD5DCE4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: _vatBlue, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryNames = widget.categories
        .map((c) => c.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    final supplierNames = widget.suppliers
        .map((s) => s.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    final validEmployeeId = widget.employees.any((e) => e.id == _employeeId)
        ? _employeeId
        : null;
    final validCategoryName = categoryNames.contains(_categoryName)
        ? _categoryName
        : null;
    final validSupplierName = supplierNames.contains(_supplierName)
        ? _supplierName
        : null;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filter expenses',
                      style: TextStyle(
                        color: _vatInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: _vatMuted),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Group by',
                style: TextStyle(
                  color: _vatInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<VatGroupBy>(
                key: ValueKey('groupBy_$_resetVersion'),
                initialValue: _groupBy,
                decoration: _fieldDecoration(),
                dropdownColor: Colors.white,
                items: const [
                  DropdownMenuItem(
                    value: VatGroupBy.month,
                    child: Text('Month'),
                  ),
                  DropdownMenuItem(
                    value: VatGroupBy.year,
                    child: Text('Year'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _groupBy = value);
                },
              ),
              // Year field only appears when Group by == Month.
              if (_groupBy == VatGroupBy.month) ...[
                const SizedBox(height: 14),
                const Text(
                  'Year',
                  style: TextStyle(
                    color: _vatInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  key: ValueKey('year_$_resetVersion'),
                  initialValue: _year,
                  decoration: _fieldDecoration(),
                  dropdownColor: Colors.white,
                  items: widget.years
                      .map(
                        (year) => DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _year = value);
                  },
                ),
              ],
              // Employee field is hidden for authenticated employee users.
              if (widget.showEmployeeField) ...[
                const SizedBox(height: 14),
                const Text(
                  'Employee',
                  style: TextStyle(
                    color: _vatInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int?>(
                  key: ValueKey('employee_$_resetVersion'),
                  initialValue: validEmployeeId,
                  isExpanded: true,
                  decoration: _fieldDecoration(),
                  dropdownColor: Colors.white,
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All employees'),
                    ),
                    ...widget.employees.map(
                      (emp) => DropdownMenuItem<int?>(
                        value: emp.id,
                        child: Text(
                          emp.fullName.isEmpty ? 'Employee #${emp.id}' : emp.fullName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _employeeId = value),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'Category',
                style: TextStyle(
                  color: _vatInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String?>(
                key: ValueKey('category_$_resetVersion'),
                initialValue: validCategoryName,
                isExpanded: true,
                decoration: _fieldDecoration(),
                dropdownColor: Colors.white,
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All categories'),
                  ),
                  ...categoryNames.map(
                    (name) => DropdownMenuItem<String?>(
                      value: name,
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _categoryName = value),
              ),
              const SizedBox(height: 14),
              const Text(
                'Supplier',
                style: TextStyle(
                  color: _vatInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String?>(
                key: ValueKey('supplier_$_resetVersion'),
                initialValue: validSupplierName,
                isExpanded: true,
                decoration: _fieldDecoration(),
                dropdownColor: Colors.white,
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All suppliers'),
                  ),
                  ...supplierNames.map(
                    (name) => DropdownMenuItem<String?>(
                      value: name,
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _supplierName = value),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _reset,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _vatInk,
                      side: const BorderSide(color: Color(0xFFD5DCE4)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Reset'),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _vatBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Apply filters'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterTag extends StatelessWidget {
  const _FilterTag({
    required this.label,
    this.isHighlighted = false,
  });

  final String label;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isHighlighted ? _vatSoftBlue : const Color(0xFFF3F6FA),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isHighlighted
              ? _vatBlue.withValues(alpha: 0.35)
              : const Color(0xFFE1E7EE),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isHighlighted ? _vatBlue : _vatMuted,
          fontSize: 12,
          fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _VatSummaryCard extends StatelessWidget {
  const _VatSummaryCard({
    required this.width,
    required this.title,
    required this.value,
  });

  final double width;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _vatBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _vatBlue,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: _vatInk,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3C6C0)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: Color(0xFFB03A2C),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF8A2B20),
                fontSize: 13,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _VatRateSkeleton extends StatelessWidget {
  const _VatRateSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5EAF0),
      highlightColor: const Color(0xFFF4F7FA),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width >= 720 ? 3 : 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 2.2,
            children: List.generate(
              3,
              (_) => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 320,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
