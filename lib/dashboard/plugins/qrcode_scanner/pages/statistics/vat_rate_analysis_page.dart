import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/services/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

const Color _vatBlue = Color(0xFF0866F5);
const Color _vatSoftBlue = Color(0xFFEFF5FF);
const Color _vatInk = Color(0xFF172B4D);
const Color _vatMuted = Color(0xFF62748A);
const Color _vatCanvas = Color(0xFFF7F9FC);
const Color _vatBorder = Color(0xFFE8EDF2);

enum VatGroupBy { month, year }

class _VatFilterState {
  const _VatFilterState({
    required this.groupBy,
    required this.year,
    this.employeeId,
    this.categoryName,
    this.supplierName,
  });

  final VatGroupBy groupBy;
  final int year;
  final int? employeeId;
  final String? categoryName;
  final String? supplierName;

  int get activeFilterCount {
    var count = 0;
    if (groupBy == VatGroupBy.year) count++;
    if (employeeId != null) count++;
    if (categoryName != null) count++;
    if (supplierName != null) count++;
    return count;
  }

  _VatFilterState copyWith({
    VatGroupBy? groupBy,
    int? year,
    int? employeeId,
    bool clearEmployee = false,
    String? categoryName,
    bool clearCategory = false,
    String? supplierName,
    bool clearSupplier = false,
  }) {
    return _VatFilterState(
      groupBy: groupBy ?? this.groupBy,
      year: year ?? this.year,
      employeeId: clearEmployee ? null : (employeeId ?? this.employeeId),
      categoryName: clearCategory ? null : (categoryName ?? this.categoryName),
      supplierName: clearSupplier ? null : (supplierName ?? this.supplierName),
    );
  }
}

class _PeriodTotal {
  const _PeriodTotal({
    required this.label,
    required this.totalVat,
    required this.totalAmount,
    required this.netAmount,
  });

  final String label;
  final double totalVat;
  final double totalAmount;
  final double netAmount;
}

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
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late _VatFilterState _filters;
  bool _isLoading = true;
  bool _canFilterByEmployee = false;
  String? _errorMessage;

  List<Receipt> _invoices = const [];
  List<Employee> _employees = const [];
  List<Category> _categories = const [];
  List<Supplier> _suppliers = const [];

  @override
  void initState() {
    super.initState();
    _filters = _VatFilterState(
      groupBy: VatGroupBy.month,
      year: DateTime.now().year,
    );
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = context.read<AuthService>();
      final invoicesActions = context.read<InvoicesActions>();
      final categoriesActions = context.read<CategoriesActions>();
      final suppliersActions = context.read<SuppliersActions>();
      final employeesActions = context.read<EmployeesActions>();

      var role = await authService.getRole();
      if (role == null || role.isEmpty) {
        try {
          final profile = await authService.getProfile();
          role = profile['role']?.toString();
        } catch (_) {
          // Keep stored role fallback when profile fetch fails.
        }
      }
      final normalizedRole = role?.trim().toLowerCase() ?? '';
      final isEmployerRole =
          normalizedRole == 'employer' || normalizedRole == 'admin';
      final canShowEmployeeFilter =
          widget.showEmployeeFilter &&
          normalizedRole != 'employee' &&
          (isEmployerRole || normalizedRole.isEmpty);

      if (!await NetworkService.isOnline()) {
        if (!mounted) return;
        setState(() {
          _canFilterByEmployee = canShowEmployeeFilter;
          _errorMessage = 'You appear to be offline. Connect and try again.';
          _isLoading = false;
        });
        return;
      }

      final invoicesFuture = invoicesActions.apiRepo.listAll();
      final categoriesFuture = _safeCategories(categoriesActions);
      final suppliersFuture = _safeSuppliers(suppliersActions);
      final employeesFuture = canShowEmployeeFilter
          ? _safeEmployees(employeesActions)
          : Future<List<Employee>>.value(const []);

      final invoices = await invoicesFuture;
      final categories = await categoriesFuture;
      final suppliers = await suppliersFuture;
      final employees = await employeesFuture;

      if (!mounted) return;
      setState(() {
        _canFilterByEmployee = canShowEmployeeFilter;
        _invoices = invoices;
        _categories = categories.isNotEmpty
            ? categories
            : _deriveCategories(invoices);
        _suppliers = suppliers.isNotEmpty
            ? suppliers
            : _deriveSuppliers(invoices);
        _employees = employees;
        if (!canShowEmployeeFilter && _filters.employeeId != null) {
          _filters = _filters.copyWith(clearEmployee: true);
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load VAT rate analysis: $error';
        _isLoading = false;
      });
    }
  }

  Future<List<Category>> _safeCategories(CategoriesActions actions) async {
    try {
      return await actions.getAllCategories();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Supplier>> _safeSuppliers(SuppliersActions actions) async {
    try {
      return await actions.getAllSuppliers();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Employee>> _safeEmployees(EmployeesActions actions) async {
    try {
      return await actions.getEmployees();
    } catch (_) {
      return const [];
    }
  }

  List<Category> _deriveCategories(List<Receipt> invoices) {
    final seen = <String, Category>{};
    for (final invoice in invoices) {
      final name = invoice.category.name.trim();
      if (name.isNotEmpty) {
        seen.putIfAbsent(name.toLowerCase(), () => invoice.category);
      }
    }
    return seen.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  List<Supplier> _deriveSuppliers(List<Receipt> invoices) {
    final seen = <String, Supplier>{};
    for (final invoice in invoices) {
      final name = invoice.supplier.name.trim();
      if (name.isNotEmpty) {
        seen.putIfAbsent(name.toLowerCase(), () => invoice.supplier);
      }
    }
    return seen.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  List<int> _availableYears() {
    final currentYear = DateTime.now().year;
    final years = <int>{currentYear};
    for (final invoice in _invoices) {
      years.add(invoice.dateInvoice.year);
    }
    final list = years.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  bool _matchesEmployee(Receipt receipt, int employeeId) {
    final emp = receipt.employee;
    if (emp == null) return false;
    final rawId = emp['id'] ?? emp['user_id'] ?? emp['employee_id'];
    final parsedId = int.tryParse(rawId?.toString() ?? '');
    if (parsedId != null) {
      return parsedId == employeeId;
    }

    Employee? selectedEmployee;
    for (final candidate in _employees) {
      if (candidate.id == employeeId) {
        selectedEmployee = candidate;
        break;
      }
    }
    if (selectedEmployee == null) return false;

    final targetName = selectedEmployee.fullName.trim().toLowerCase();
    final candidateName = _extractEmployeeName(emp)?.trim().toLowerCase();
    return targetName.isNotEmpty && candidateName == targetName;
  }

  String? _extractEmployeeName(Map<String, dynamic> employee) {
    final displayName = employee['display_name']?.toString().trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final name = employee['name']?.toString().trim();
    if (name != null && name.isNotEmpty) return name;
    final first = employee['firstname']?.toString().trim() ?? '';
    final last = employee['lastname']?.toString().trim() ?? '';
    final full = '$first $last'.trim();
    return full.isNotEmpty ? full : employee['email']?.toString();
  }

  List<Receipt> _filteredInvoices() {
    return _invoices.where((invoice) {
      if (_filters.groupBy == VatGroupBy.month &&
          invoice.dateInvoice.year != _filters.year) {
        return false;
      }
      if (_canFilterByEmployee && _filters.employeeId != null) {
        if (!_matchesEmployee(invoice, _filters.employeeId!)) {
          return false;
        }
      }
      if (_filters.categoryName != null &&
          invoice.category.name.trim().toLowerCase() !=
              _filters.categoryName!.trim().toLowerCase()) {
        return false;
      }
      if (_filters.supplierName != null &&
          invoice.supplier.name.trim().toLowerCase() !=
              _filters.supplierName!.trim().toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
  }

  List<_PeriodTotal> _buildPeriodRows(List<Receipt> filtered) {
    if (_filters.groupBy == VatGroupBy.month) {
      return List<_PeriodTotal>.generate(12, (index) {
        final monthNum = index + 1;
        final monthItems = filtered.where(
          (item) => item.dateInvoice.month == monthNum,
        );
        return _PeriodTotal(
          label: _shortMonths[index],
          totalVat: monthItems.fold(0.0, (sum, item) => sum + item.vat),
          totalAmount: monthItems.fold(
            0.0,
            (sum, item) => sum + item.totalAmount,
          ),
          netAmount: monthItems.fold(0.0, (sum, item) => sum + item.netAmount),
        );
      });
    }

    if (filtered.isEmpty) {
      return [
        _PeriodTotal(
          label: DateTime.now().year.toString(),
          totalVat: 0,
          totalAmount: 0,
          netAmount: 0,
        ),
      ];
    }

    final grouped = <int, List<Receipt>>{};
    for (final item in filtered) {
      grouped.putIfAbsent(item.dateInvoice.year, () => []).add(item);
    }
    final years = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return years.map((year) {
      final items = grouped[year]!;
      return _PeriodTotal(
        label: year.toString(),
        totalVat: items.fold(0.0, (sum, item) => sum + item.vat),
        totalAmount: items.fold(0.0, (sum, item) => sum + item.totalAmount),
        netAmount: items.fold(0.0, (sum, item) => sum + item.netAmount),
      );
    }).toList();
  }

  Future<void> _openFilterPopup() async {
    final years = _availableYears();
    final updated = await showDialog<_VatFilterState>(
      context: context,
      builder: (dialogContext) => _VatFilterPopup(
        initialFilters: _filters,
        years: years,
        showEmployeeField: _canFilterByEmployee,
        employees: _employees,
        categories: _categories,
        suppliers: _suppliers,
      ),
    );
    if (updated != null && mounted) {
      setState(() => _filters = updated);
    }
  }

  String _formatCurrency(double value) => '${value.toStringAsFixed(2)} \$';

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredInvoices();
    final totalVat = filtered.fold<double>(0.0, (sum, item) => sum + item.vat);
    final totalNet = filtered.fold<double>(
      0.0,
      (sum, item) => sum + item.netAmount,
    );
    final effectiveVatRate = totalNet > 0 ? (totalVat / totalNet) * 100 : 0.0;
    final periodRows = _buildPeriodRows(filtered);

    return Container(
      color: _vatCanvas,
      child: RefreshIndicator(
        color: _vatBlue,
        onRefresh: _loadData,
        child: _isLoading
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
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _ErrorBanner(
                            message: _errorMessage!,
                            onRetry: _loadData,
                          ),
                        ],
                        const SizedBox(height: 18),
                        _buildSummaryCards(
                          width: width - (horizontalPadding * 2),
                          effectiveVatRate: effectiveVatRate,
                          totalVat: totalVat,
                          totalNet: totalNet,
                        ),
                        const SizedBox(height: 18),
                        _buildBreakdownCard(
                          rows: periodRows,
                          hasMatchingExpenses: filtered.isNotEmpty,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildHeader(bool isWide) {
    final subtitle = _canFilterByEmployee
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

    final filterCount = _filters.activeFilterCount;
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
    String? employeeLabel;
    if (_canFilterByEmployee && _filters.employeeId != null) {
      for (final emp in _employees) {
        if (emp.id == _filters.employeeId) {
          employeeLabel = emp.fullName;
          break;
        }
      }
    }

    final chips = <Widget>[
      _FilterTag(
        label:
            'Group by: ${_filters.groupBy == VatGroupBy.month ? 'Month' : 'Year'}',
      ),
      if (_filters.groupBy == VatGroupBy.month)
        _FilterTag(label: 'Year: ${_filters.year}'),
      if (_canFilterByEmployee)
        _FilterTag(
          label: 'Employee: ${employeeLabel ?? 'All employees'}',
          isHighlighted: _filters.employeeId != null,
        ),
      _FilterTag(
        label: 'Category: ${_filters.categoryName ?? 'All categories'}',
        isHighlighted: _filters.categoryName != null,
      ),
      _FilterTag(
        label: 'Supplier: ${_filters.supplierName ?? 'All suppliers'}',
        isHighlighted: _filters.supplierName != null,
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
    required List<_PeriodTotal> rows,
    required bool hasMatchingExpenses,
  }) {
    final isMonthly = _filters.groupBy == VatGroupBy.month;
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

  Widget _buildTableRow(_PeriodTotal row) {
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

  final _VatFilterState initialFilters;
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
      _VatFilterState(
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
