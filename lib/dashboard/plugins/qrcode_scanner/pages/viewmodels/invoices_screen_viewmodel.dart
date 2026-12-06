import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';

class InvoicesScreenViewModel extends ChangeNotifier {
  InvoicesScreenViewModel({
    required InvoicesActions invoicesActions,
    CategoriesActions? categoriesActions,
    SuppliersActions? suppliersActions,
  }) : _invoicesActions = invoicesActions,
       _categoriesActions = categoriesActions,
       _suppliersActions = suppliersActions;

  static const int defaultPageSize = 10;
  static const pageSizes = [10, 20, 50, 100];
  static const currencies = ['KES', 'USD', 'EUR'];

  final InvoicesActions _invoicesActions;
  final CategoriesActions? _categoriesActions;
  final SuppliersActions? _suppliersActions;
  final List<Receipt> _invoices = [];
  List<Category> _categories = const [];
  List<Supplier> _suppliers = const [];
  Map<String, dynamic> _activeFilters = const {};
  Map<String, dynamic> _totals = const {};
  DateTime? _dateFrom;
  DateTime? _dateTo;
  int? _categoryId;
  int? _supplierId;
  String? _currency = 'KES';
  int _currentPage = 0;
  int _pageSize = defaultPageSize;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isLoadingFilterOptions = false;
  bool _hasMore = true;
  bool _disposed = false;
  Object? _error;
  Object? _filterOptionsError;

  List<Receipt> get invoices => List.unmodifiable(_invoices);
  List<Category> get categories => List.unmodifiable(_categories);
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  Map<String, dynamic> get activeFilters =>
      Map<String, dynamic>.unmodifiable(_activeFilters);
  Map<String, dynamic> get totals => Map<String, dynamic>.unmodifiable(_totals);
  int get currentPage => _currentPage;
  int get pageSize => _pageSize;
  int get totalInvoices => _readInt(_totals['total']) ?? _invoices.length;
  double get totalAmount =>
      _readDouble(_totals['total_amount']) ??
      _invoices.fold(0, (total, invoice) => total + invoice.totalAmount);
  double get netAmount =>
      _readDouble(_totals['net_amount']) ??
      _invoices.fold(0, (total, invoice) => total + invoice.netAmount);
  bool get hasServerAmountTotals =>
      _totals.containsKey('total_amount') && _totals.containsKey('net_amount');
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingFilterOptions => _isLoadingFilterOptions;
  bool get hasMore => _hasMore;
  Object? get error => _error;
  Object? get filterOptionsError => _filterOptionsError;
  DateTime? get dateFrom => _dateFrom;
  DateTime? get dateTo => _dateTo;
  int? get categoryId => _categoryId;
  int? get supplierId => _supplierId;
  String? get currency => _currency;

  Future<void> loadFilterOptions() async {
    if (_categoriesActions == null && _suppliersActions == null) return;
    _isLoadingFilterOptions = true;
    _filterOptionsError = null;
    notifyListeners();

    if (_categoriesActions != null) {
      try {
        _categories = await _categoriesActions.getAllCategories();
      } catch (error) {
        debugPrint('Error loading invoice categories: $error');
        _filterOptionsError = error;
      }
    }

    if (_suppliersActions != null) {
      try {
        _suppliers = await _suppliersActions.getAllSuppliers();
      } catch (error) {
        debugPrint('Error loading invoice suppliers: $error');
        _filterOptionsError = error;
      }
    }
    if (_disposed) return;
    _isLoadingFilterOptions = false;
    notifyListeners();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    _dateFrom = from;
    _dateTo = to;
    notifyListeners();
  }

  void setCategoryId(int? value) {
    _categoryId = value;
    notifyListeners();
  }

  void setSupplierId(int? value) {
    _supplierId = value;
    notifyListeners();
  }

  void setCurrency(String? value) {
    _currency = value;
    notifyListeners();
  }

  Future<void> changePageSize(int? value) async {
    if (value == null || !pageSizes.contains(value) || value == _pageSize) {
      return;
    }
    _pageSize = value;
    await loadInvoices();
  }

  Future<void> applyFilters() {
    _activeFilters = _buildFilters();
    return loadInvoices();
  }

  Future<void> clearFilters() async {
    _dateFrom = null;
    _dateTo = null;
    _categoryId = null;
    _supplierId = null;
    _currency = null;
    _activeFilters = const {};
    await loadInvoices();
  }

  Future<void> loadInvoices({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoading || _isLoadingMore || !_hasMore) return;
      _isLoadingMore = true;
      _error = null;
    } else {
      _isLoading = true;
      _isLoadingMore = false;
      _currentPage = 0;
      _hasMore = true;
      _error = null;
      _totals = const {};
      _invoices.clear();
    }
    notifyListeners();

    final requestedPage = loadMore ? _currentPage + 1 : 1;
    try {
      final result = await _invoicesActions.getInvoices(
        filter: _activeFilters.isEmpty ? null : _activeFilters,
        currentPage: requestedPage,
        pageSize: _pageSize,
      );
      if (_disposed) return;
      _invoices.addAll(result.items);
      if (result.totals.isNotEmpty) _totals = result.totals;
      _currentPage = result.currentPage;
      _hasMore = result.hasMore;
      _isLoading = false;
      _isLoadingMore = false;
    } catch (error) {
      if (_disposed) return;
      _error = error;
      _isLoading = false;
      _isLoadingMore = false;
    }
    notifyListeners();
  }

  Future<void> deleteInvoice(int invoiceId) async {
    await _invoicesActions.deleteInvoice(invoiceId);
  }

  Map<String, dynamic> _buildFilters() {
    final filters = <String, dynamic>{};
    if (_dateFrom != null && _dateTo != null) {
      filters['date_invoice'] = {
        'type': 'date',
        'operator': 'between',
        'value': [_dateString(_dateFrom!), _dateString(_dateTo!)],
      };
    } else if (_dateFrom != null) {
      filters['date_invoice'] = {
        'type': 'date',
        'operator': 'gte',
        'value': _dateString(_dateFrom!),
      };
    } else if (_dateTo != null) {
      filters['date_invoice'] = {
        'type': 'date',
        'operator': 'lte',
        'value': _dateString(_dateTo!),
      };
    }
    if (_categoryId case final categoryId?) {
      filters['category'] = {
        'type': 'object_select',
        'operator': 'exact',
        'value': categoryId,
      };
    }
    if (_supplierId case final supplierId?) {
      filters['supplier'] = {
        'type': 'object_select',
        'operator': 'exact',
        'value': supplierId,
      };
    }
    if (_currency case final currency?) {
      filters['currency'] = {
        'type': 'string',
        'operator': 'eq',
        'value': currency,
      };
    }
    return filters;
  }

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  int? _readInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  double? _readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
