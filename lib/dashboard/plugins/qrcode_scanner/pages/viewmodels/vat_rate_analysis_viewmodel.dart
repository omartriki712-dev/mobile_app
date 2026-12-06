import 'package:flutter/foundation.dart' show ChangeNotifier;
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

enum VatGroupBy { month, year }

class VatRateFilters {
  const VatRateFilters({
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

  VatRateFilters copyWith({
    VatGroupBy? groupBy,
    int? year,
    int? employeeId,
    bool clearEmployee = false,
    String? categoryName,
    bool clearCategory = false,
    String? supplierName,
    bool clearSupplier = false,
  }) {
    return VatRateFilters(
      groupBy: groupBy ?? this.groupBy,
      year: year ?? this.year,
      employeeId: clearEmployee ? null : (employeeId ?? this.employeeId),
      categoryName: clearCategory ? null : (categoryName ?? this.categoryName),
      supplierName: clearSupplier ? null : (supplierName ?? this.supplierName),
    );
  }
}

class VatPeriodTotal {
  const VatPeriodTotal({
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

class VatRateAnalysisViewModel extends ChangeNotifier {
  VatRateAnalysisViewModel({
    required AuthService authService,
    required InvoicesActions invoicesActions,
    required CategoriesActions categoriesActions,
    required SuppliersActions suppliersActions,
    required EmployeesActions employeesActions,
    required bool showEmployeeFilter,
  }) : _authService = authService,
       _invoicesActions = invoicesActions,
       _categoriesActions = categoriesActions,
       _suppliersActions = suppliersActions,
       _employeesActions = employeesActions,
       _showEmployeeFilter = showEmployeeFilter,
       _filters = VatRateFilters(
         groupBy: VatGroupBy.month,
         year: DateTime.now().year,
       );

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

  final AuthService _authService;
  final InvoicesActions _invoicesActions;
  final CategoriesActions _categoriesActions;
  final SuppliersActions _suppliersActions;
  final EmployeesActions _employeesActions;
  final bool _showEmployeeFilter;

  VatRateFilters _filters;
  bool _isLoading = true;
  bool _canFilterByEmployee = false;
  bool _disposed = false;
  String? _errorMessage;
  List<Receipt> _invoices = const [];
  List<Employee> _employees = const [];
  List<Category> _categories = const [];
  List<Supplier> _suppliers = const [];

  VatRateFilters get filters => _filters;
  bool get isLoading => _isLoading;
  bool get canFilterByEmployee => _canFilterByEmployee;
  String? get errorMessage => _errorMessage;
  List<Employee> get employees => _employees;
  List<Category> get categories => _categories;
  List<Supplier> get suppliers => _suppliers;

  List<Receipt> get filteredInvoices => _invoices.where((invoice) {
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

  double get totalVat =>
      filteredInvoices.fold(0.0, (sum, item) => sum + item.vat);

  double get totalNet =>
      filteredInvoices.fold(0.0, (sum, item) => sum + item.netAmount);

  double get effectiveVatRate =>
      totalNet > 0 ? (totalVat / totalNet) * 100 : 0.0;

  List<VatPeriodTotal> get periodRows => _buildPeriodRows(filteredInvoices);

  void setFilters(VatRateFilters filters) {
    _filters = filters;
    notifyListeners();
  }

  List<int> availableYears() {
    final years = <int>{DateTime.now().year};
    for (final invoice in _invoices) {
      years.add(invoice.dateInvoice.year);
    }
    return years.toList()..sort((a, b) => b.compareTo(a));
  }

  String? employeeLabel(int? employeeId) {
    if (!_canFilterByEmployee || employeeId == null) return null;
    for (final employee in _employees) {
      if (employee.id == employeeId) return employee.fullName;
    }
    return null;
  }

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var role = await _authService.getRole();
      if (role == null || role.isEmpty) {
        try {
          final profile = await _authService.getProfile();
          role = profile['role']?.toString();
        } catch (_) {
          // Keep the stored role fallback when profile fetch fails.
        }
      }
      final normalizedRole = role?.trim().toLowerCase() ?? '';
      final isEmployerRole =
          normalizedRole == 'employer' || normalizedRole == 'admin';
      final canShowEmployeeFilter =
          _showEmployeeFilter &&
          normalizedRole != 'employee' &&
          (isEmployerRole || normalizedRole.isEmpty);

      if (!await NetworkService.isOnline()) {
        if (_disposed) return;
        _canFilterByEmployee = canShowEmployeeFilter;
        _errorMessage = 'You appear to be offline. Connect and try again.';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final invoicesFuture = _invoicesActions.apiRepo.listAll();
      final categoriesFuture = _safeCategories();
      final suppliersFuture = _safeSuppliers();
      final employeesFuture = canShowEmployeeFilter
          ? _safeEmployees()
          : Future<List<Employee>>.value(const []);

      final invoices = await invoicesFuture;
      final categories = await categoriesFuture;
      final suppliers = await suppliersFuture;
      final employees = await employeesFuture;

      if (_disposed) return;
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
      notifyListeners();
    } catch (error) {
      if (_disposed) return;
      _errorMessage = 'Could not load VAT rate analysis: $error';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Category>> _safeCategories() async {
    try {
      return await _categoriesActions.getAllCategories();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Supplier>> _safeSuppliers() async {
    try {
      return await _suppliersActions.getAllSuppliers();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Employee>> _safeEmployees() async {
    try {
      return await _employeesActions.getEmployees();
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

  bool _matchesEmployee(Receipt receipt, int employeeId) {
    final employee = receipt.employee;
    if (employee == null) return false;
    final rawId =
        employee['id'] ?? employee['user_id'] ?? employee['employee_id'];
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
    final candidateName = _extractEmployeeName(employee)?.trim().toLowerCase();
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

  List<VatPeriodTotal> _buildPeriodRows(List<Receipt> filtered) {
    if (_filters.groupBy == VatGroupBy.month) {
      return List<VatPeriodTotal>.generate(12, (index) {
        final monthNum = index + 1;
        final monthItems = filtered.where(
          (item) => item.dateInvoice.month == monthNum,
        );
        return VatPeriodTotal(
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
        VatPeriodTotal(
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
      return VatPeriodTotal(
        label: year.toString(),
        totalVat: items.fold(0.0, (sum, item) => sum + item.vat),
        totalAmount: items.fold(0.0, (sum, item) => sum + item.totalAmount),
        netAmount: items.fold(0.0, (sum, item) => sum + item.netAmount),
      );
    }).toList();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
