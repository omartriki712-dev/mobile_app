import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

class InvoiceFormViewModel extends BaseViewModel {
  InvoiceFormViewModel({
    required InvoicesActions invoicesActions,
    required CategoriesActions categoriesActions,
    required SuppliersActions suppliersActions,
    required EmployeesActions employeesActions,
    required List<Category> categories,
    required List<Supplier> suppliers,
    required bool isEmployer,
    Receipt? initialInvoice,
    Map<String, dynamic>? initialData,
  }) : _invoicesActions = invoicesActions,
       _categoriesActions = categoriesActions,
       _suppliersActions = suppliersActions,
       _employeesActions = employeesActions,
       _categories = List.of(categories),
       _suppliers = List.of(suppliers),
       _isEmployer = isEmployer {
    _initializeFields(initialInvoice, initialData);
    totalController.addListener(_recalculateAmounts);
    vatRateController.addListener(_recalculateAmounts);
    unawaited(_loadEmployeeOptions());
  }

  final InvoicesActions _invoicesActions;
  final CategoriesActions _categoriesActions;
  final SuppliersActions _suppliersActions;
  final EmployeesActions _employeesActions;
  final List<Category> _categories;
  final List<Supplier> _suppliers;

  final formKey = GlobalKey<FormState>();
  final controlledInvoiceNumberController = TextEditingController();
  final traderSystemInvoiceNumberController = TextEditingController();
  final dateController = TextEditingController();
  final employeeController = TextEditingController();
  final supplierController = TextEditingController();
  final netAmountController = TextEditingController();
  final currencyController = TextEditingController();
  final vatRateController = TextEditingController();
  final totalController = TextEditingController();
  final categoryController = TextEditingController();
  final paymentMethodController = TextEditingController();
  final notesController = TextEditingController();
  final mpesaReferenceController = TextEditingController();
  final vatController = TextEditingController();

  final List<String> vatRateOptions = ['16%', '5%', '8%', '0%'];

  DateTime? _selectedDate;
  int? _id;
  int? _pendingEmployeeId;
  int? _selectedEmployeeId;
  bool _isSaving = false;
  final bool _isEmployer;
  bool _isLoadingEmployeeOptions = true;
  String? _saveError;
  String? _employeeOptionsError;
  List<Employee> _employees = const [];

  DateTime? get selectedDate => _selectedDate;
  List<Category> get categories => List.unmodifiable(_categories);
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  List<Employee> get employees => List.unmodifiable(_employees);
  int? get selectedEmployeeId => _selectedEmployeeId;
  bool get isEmployer => _isEmployer;
  bool get isLoadingEmployeeOptions => _isLoadingEmployeeOptions;
  String? get employeeOptionsError => _employeeOptionsError;
  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    dateController.text = DateFormat('yyyy/MM/dd').format(date);
    notifyStateChanged();
  }

  void setPaymentMethod(String? value) {
    paymentMethodController.text = value ?? '';
    notifyStateChanged();
  }

  void setCurrency(String? value) {
    currencyController.text = value ?? '';
    notifyStateChanged();
  }

  void selectEmployee(Employee employee) {
    if (!_isEmployer || !_employees.any((item) => item.id == employee.id)) {
      return;
    }
    _selectedEmployeeId = employee.id;
    employeeController.text = _employeeLabel(employee);
    notifyStateChanged();
  }

  void clearEmployeeSelection(String _) {
    if (_selectedEmployeeId == null) return;
    _selectedEmployeeId = null;
    notifyStateChanged();
  }

  Future<void> _loadEmployeeOptions() async {
    try {
      if (!_isEmployer) return;

      _employees = await _employeesActions.getEmployees();
      if (_pendingEmployeeId != null) {
        for (final employee in _employees) {
          if (employee.id == _pendingEmployeeId) {
            _selectedEmployeeId = employee.id;
            employeeController.text = _employeeLabel(employee);
            break;
          }
        }
      }
    } catch (error) {
      _employeeOptionsError = error.toString();
    } finally {
      _isLoadingEmployeeOptions = false;
      if (!isDisposed) notifyStateChanged();
    }
  }

  void _recalculateAmounts() {
    final total = double.tryParse(totalController.text);
    final vatRate = double.tryParse(vatRateController.text.replaceAll('%', ''));
    if (total == null || vatRate == null || vatRate <= -100) return;

    final netAmount = ((total / (1 + vatRate * 0.01)) * 100).truncateToDouble() / 100;
    netAmountController.text = netAmount.toStringAsFixed(2);
    vatController.text = (total - netAmount).toStringAsFixed(2);
  }

  void _initializeFields(Receipt? invoice, Map<String, dynamic>? data) {
    if (invoice != null) {
      _id = invoice.id;
      _pendingEmployeeId = _employeeId(invoice.employee);
      controlledInvoiceNumberController.text =
          invoice.controlledInvoiceNumber ?? '';
      traderSystemInvoiceNumberController.text =
          invoice.traderSystemInvoiceNumber ?? '';
      _selectedDate = invoice.dateInvoice;
      dateController.text = DateFormat(
        'yyyy/MM/dd',
      ).format(invoice.dateInvoice);
      supplierController.text = invoice.supplier.name;
      categoryController.text = invoice.category.name;
      totalController.text = invoice.totalAmount.toString();
      netAmountController.text = invoice.netAmount.toString();
      vatController.text = invoice.vat.toString();
      _addVatRateOption('${invoice.vatRate}%');
      vatRateController.text = '${invoice.vatRate}%';
      currencyController.text = invoice.currency;
      paymentMethodController.text = invoice.paymentMethod;
      mpesaReferenceController.text = invoice.mPesaReference ?? '';
      notesController.text = invoice.notes ?? '';
      return;
    }

    if (data == null) return;

    _id = int.tryParse(data['id']?.toString() ?? '');
    _pendingEmployeeId = _employeeId(
      data['employee'] ?? data['employee_id'] ?? data['employeeId'],
    );
    controlledInvoiceNumberController.text =
        data['controlledInvoiceNumber']?.toString() ??
        data['controlInvoiceNumber']?.toString() ??
        data['controlled_invoice_number']?.toString() ??
        '';
    traderSystemInvoiceNumberController.text =
        data['traderInvoiceNumber']?.toString() ??
        data['traderSystemInvoiceNumber']?.toString() ??
        data['trader_invoice_number']?.toString() ??
        '';

    final rawDate =
        data['dateInvoice']?.toString() ??
        data['date']?.toString() ??
        data['date_invoice']?.toString();
    if (rawDate != null) {
      _selectedDate =
          DateTime.tryParse(rawDate) ??
          DateFormat('yyyy/MM/dd').tryParse(rawDate) ??
          DateFormat('dd/MM/yyyy').tryParse(rawDate);
      if (_selectedDate != null) {
        dateController.text = DateFormat('yyyy/MM/dd').format(_selectedDate!);
      }
    }

    final rawVatRate =
        data['tva']?.toString() ??
        data['vatRate']?.toString() ??
        data['vat_rate']?.toString();
    if (rawVatRate != null) {
      final formattedVatRate = rawVatRate.contains('%')
          ? rawVatRate
          : '$rawVatRate%';
      _addVatRateOption(formattedVatRate);
      vatRateController.text = formattedVatRate;
    }

    totalController.text =
        data['totalAmount']?.toString() ??
        data['total_amount']?.toString() ??
        data['total']?.toString() ??
        '';
    netAmountController.text =
        data['netAmount']?.toString() ?? data['net_amount']?.toString() ?? '';
    vatController.text = data['vat']?.toString() ?? '';
    supplierController.text = _relatedName(data['supplier']);
    categoryController.text = _relatedName(data['category']);
    notesController.text = data['notes']?.toString() ?? '';
    currencyController.text = data['currency']?.toString() ?? '';
    paymentMethodController.text =
        data['paymentMethod']?.toString() ??
        data['payment_method']?.toString() ??
        '';
    mpesaReferenceController.text =
        data['mPesaReference']?.toString() ??
        data['mpesa_reference']?.toString() ??
        '';
  }

  void _addVatRateOption(String value) {
    if (!vatRateOptions.contains(value)) {
      vatRateOptions.insert(0, value);
    }
  }

  String _relatedName(dynamic value) {
    if (value is Map) return value['name']?.toString() ?? '';
    return value?.toString() ?? '';
  }

  int? _employeeId(dynamic value) {
    if (value is Map) {
      value = value['id'] ?? value['employee_id'] ?? value['user_id'];
    }
    return int.tryParse(value?.toString() ?? '');
  }

  String _employeeLabel(Employee employee) => employee.fullName.isEmpty
      ? 'Employee #${employee.id}'
      : employee.fullName;

  Future<bool> addCategory(String name) async {
    final category = await _categoriesActions.createCategory(
      Category(name: name),
    );
    if (isDisposed) return false;
    _categories.add(category);
    categoryController.text = category.name;
    notifyStateChanged();
    return true;
  }

  Future<bool> addSupplier(String name) async {
    final supplier = await _suppliersActions.createSupplier(
      Supplier(name: name),
    );
    if (isDisposed) return false;
    _suppliers.add(supplier);
    supplierController.text = supplier.name;
    notifyStateChanged();
    return true;
  }

  Future<bool> save() async {
    _saveError = null;
    if (_isSaving || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }
    if (_isEmployer &&
        !_employees.any((employee) => employee.id == _selectedEmployeeId)) {
      _saveError = _employeeOptionsError ?? 'Select an employee.';
      notifyStateChanged();
      return false;
    }

    _isSaving = true;
    notifyStateChanged();

    try {
      final date = DateFormat('yyyy/MM/dd').parse(dateController.text.trim());
      final receipt = Receipt(
        id: _id,
        controlledInvoiceNumber: controlledInvoiceNumberController.text.trim(),
        traderSystemInvoiceNumber: traderSystemInvoiceNumberController.text
            .trim(),
        dateInvoice: date,
        supplier: Supplier(name: supplierController.text.trim()),
        totalAmount: double.parse(totalController.text.trim()),
        vat: double.parse(vatController.text.trim()),
        vatRate: double.parse(
          vatRateController.text.trim().replaceAll('%', ''),
        ),
        netAmount: double.parse(netAmountController.text.trim()),
        currency: currencyController.text.trim(),
        category: Category(name: categoryController.text.trim()),
        employee: _isEmployer ? {'id': _selectedEmployeeId} : null,
        notes: notesController.text.trim(),
        mPesaReference: mpesaReferenceController.text.trim(),
        paymentMethod: paymentMethodController.text.trim(),
      );
      final response = _id != null
          ? await _invoicesActions.updateInvoice(receipt)
          : await _invoicesActions.createInvoice(receipt);

      if (isDisposed) return false;
      if (response == null || response['status'] != null) {
        _saveError = 'An error occurred while saving the data.';
        return false;
      }

      dateController.clear();
      employeeController.clear();
      _selectedEmployeeId = null;
      supplierController.clear();
      netAmountController.clear();
      vatRateController.clear();
      totalController.clear();
      vatController.clear();
      currencyController.clear();
      categoryController.clear();
      paymentMethodController.clear();
      notesController.clear();
      return true;
    } catch (error) {
      _saveError = 'An error occurred while saving the data: $error';
      return false;
    } finally {
      _isSaving = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    controlledInvoiceNumberController.dispose();
    traderSystemInvoiceNumberController.dispose();
    dateController.dispose();
    employeeController.dispose();
    supplierController.dispose();
    netAmountController.dispose();
    currencyController.dispose();
    vatRateController.dispose();
    totalController.dispose();
    categoryController.dispose();
    paymentMethodController.dispose();
    notesController.dispose();
    mpesaReferenceController.dispose();
    vatController.dispose();
    super.dispose();
  }
}
