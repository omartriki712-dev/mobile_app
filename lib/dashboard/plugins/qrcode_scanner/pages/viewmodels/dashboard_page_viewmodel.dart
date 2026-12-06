import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/services/network_service.dart';

class DashboardPageViewModel extends ChangeNotifier {
  DashboardPageViewModel({
    required AuthService authService,
    required InvoicesActions invoicesActions,
    required EmployeesActions employeesActions,
  }) : _authService = authService,
       _invoicesActions = invoicesActions,
       _employeesActions = employeesActions;

  static const List<String> currencies = ['KES', 'USD', 'EUR'];

  final AuthService _authService;
  final InvoicesActions _invoicesActions;
  final EmployeesActions _employeesActions;

  String _pendingCurrency = 'KES';
  String _appliedCurrency = 'KES';
  bool _isLoading = true;
  String? _errorMessage;
  bool _isEmployer = false;
  int _employeeCount = 0;
  List<Receipt> _allInvoices = const [];
  int _loadGeneration = 0;
  bool _disposed = false;

  String get pendingCurrency => _pendingCurrency;
  String get appliedCurrency => _appliedCurrency;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmployer => _isEmployer;
  int get employeeCount => _employeeCount;

  Future<void> loadDashboardData() async {
    final requestGeneration = ++_loadGeneration;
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
          // Keep the null role fallback if profile lookup is unavailable.
        }
      }
      final normalizedRole = role?.toLowerCase();
      final isEmployer =
          normalizedRole == 'employer' || normalizedRole == 'admin';

      if (!await NetworkService.isOnline()) {
        if (_isStale(requestGeneration)) return;
        _isEmployer = isEmployer;
        _errorMessage = 'You appear to be offline. Connect and try again.';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final invoicesFuture = _invoicesActions.apiRepo.listAll();
      final employeesFuture = isEmployer
          ? _loadEmployeeCount()
          : Future<int?>.value(null);

      final invoices = await invoicesFuture;
      final employeeCount = await employeesFuture;

      if (_isStale(requestGeneration)) return;
      _isEmployer = isEmployer;
      _allInvoices = invoices;
      if (employeeCount != null) {
        _employeeCount = employeeCount;
      }
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      if (_isStale(requestGeneration)) return;
      _errorMessage = 'Could not load overview data: $error';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int?> _loadEmployeeCount() async {
    try {
      final list = await _employeesActions.getEmployees();
      return list.length;
    } catch (_) {
      return null;
    }
  }

  void setPendingCurrency(String currency) {
    if (!currencies.contains(currency) || currency == _pendingCurrency) return;
    _pendingCurrency = currency;
    notifyListeners();
  }

  Future<void> applyCurrency() async {
    _appliedCurrency = _pendingCurrency;
    notifyListeners();
    await loadDashboardData();
  }

  DashboardOverview overviewFor(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final currencyInvoices = _allInvoices
        .where(
          (invoice) =>
              normalizeCurrency(invoice.currency) == _appliedCurrency,
        )
        .toList();
    final todayInvoices = currencyInvoices
        .where((invoice) => _isSameDay(invoice.dateInvoice, today))
        .toList();
    final expensesToday = todayInvoices.fold<double>(
      0.0,
      (sum, invoice) => sum + invoice.totalAmount,
    );
    final totalExpenses = currencyInvoices.fold<double>(
      0.0,
      (sum, invoice) => sum + invoice.totalAmount,
    );
    final days = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
    final dailyExpenses = <double>[
      for (final day in days)
        currencyInvoices
            .where((invoice) => _isSameDay(invoice.dateInvoice, day))
            .fold(0.0, (sum, invoice) => sum + invoice.totalAmount),
    ];
    final dailyVolumes = <double>[
      for (final day in days)
        currencyInvoices
            .where((invoice) => _isSameDay(invoice.dateInvoice, day))
            .length
            .toDouble(),
    ];

    return DashboardOverview(
      today: today,
      currencyInvoices: currencyInvoices,
      todayInvoices: todayInvoices,
      expensesToday: expensesToday,
      totalExpenses: totalExpenses,
      days: days,
      dailyExpenses: dailyExpenses,
      dailyVolumes: dailyVolumes,
    );
  }

  String normalizeCurrency(String raw) {
    final value = raw.trim().toLowerCase();
    if (value.isEmpty ||
        value.contains('kes') ||
        value.contains('ksh') ||
        value.contains('shilling')) {
      return 'KES';
    }
    if (value.contains('usd') ||
        value.contains('dollar') ||
        value.contains('\$')) {
      return 'USD';
    }
    if (value.contains('eur') || value.contains('euro') || value.contains('€')) {
      return 'EUR';
    }
    return raw.trim().toUpperCase();
  }

  String currencyPrefix(String code) {
    switch (code) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'KES':
      default:
        return 'KSh ';
    }
  }

  String formatMoney(double amount, String currencyCode) {
    final prefix = currencyPrefix(currencyCode);
    final isWhole = (amount - amount.roundToDouble()).abs() < 0.005;
    final formatter = NumberFormat.decimalPattern('en_US');
    if (isWhole) {
      return '$prefix${formatter.format(amount.round())}';
    }
    final decimalFormatter = NumberFormat('#,##0.00', 'en_US');
    return '$prefix${decimalFormatter.format(amount)}';
  }

  String compactAxisNumber(double value) {
    final abs = value.abs();
    if (abs >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    if ((value - value.roundToDouble()).abs() < 0.005) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isStale(int generation) => _disposed || generation != _loadGeneration;

  @override
  void dispose() {
    _disposed = true;
    _loadGeneration++;
    super.dispose();
  }
}

class DashboardOverview {
  const DashboardOverview({
    required this.today,
    required this.currencyInvoices,
    required this.todayInvoices,
    required this.expensesToday,
    required this.totalExpenses,
    required this.days,
    required this.dailyExpenses,
    required this.dailyVolumes,
  });

  final DateTime today;
  final List<Receipt> currencyInvoices;
  final List<Receipt> todayInvoices;
  final double expensesToday;
  final double totalExpenses;
  final List<DateTime> days;
  final List<double> dailyExpenses;
  final List<double> dailyVolumes;
}
