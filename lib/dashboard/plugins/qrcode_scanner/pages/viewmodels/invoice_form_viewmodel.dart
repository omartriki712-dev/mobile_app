import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';

class InvoiceFormPageViewModel extends ChangeNotifier {
  InvoiceFormPageViewModel({
    required CategoriesActions categoriesActions,
    required SuppliersActions suppliersActions,
    required InvoicesActions invoicesActions,
    Map<String, dynamic>? initialData,
  }) : _categoriesActions = categoriesActions,
       _suppliersActions = suppliersActions,
       _invoicesActions = invoicesActions,
       initialData = initialData == null ? null : Map.of(initialData) {
    formData = _fetchInvoiceFormData();
  }

  final CategoriesActions _categoriesActions;
  final SuppliersActions _suppliersActions;
  final InvoicesActions _invoicesActions;

  final Map<String, dynamic>? initialData;
  late Future<InvoiceFormData> formData;
  bool _disposed = false;

  Future<InvoiceFormData> _fetchInvoiceFormData() async {
    final categoriesFuture = _categoriesActions.getAllCategories();
    final suppliersFuture = _suppliersActions.getAllSuppliers();
    final id = int.tryParse(initialData?['id']?.toString() ?? '');
    final invoiceFuture = id == null
        ? Future<Receipt?>.value(null)
        : _invoicesActions.getInvoice(id);

    final categories = await categoriesFuture;
    final suppliers = await suppliersFuture;
    final invoice = await invoiceFuture;
    if (id != null && invoice == null) {
      throw StateError('Invoice $id could not be loaded.');
    }
    return InvoiceFormData(
      categories: categories,
      suppliers: suppliers,
      invoice: invoice,
    );
  }

  void retry() {
    if (_disposed) return;
    formData = _fetchInvoiceFormData();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class InvoiceFormData {
  const InvoiceFormData({
    required this.categories,
    required this.suppliers,
    required this.invoice,
  });

  final List<Category> categories;
  final List<Supplier> suppliers;
  final Receipt? invoice;
}
