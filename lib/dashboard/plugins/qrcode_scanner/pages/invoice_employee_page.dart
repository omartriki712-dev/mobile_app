import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/invoice_form_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:provider/provider.dart';

class InvoiceEmployeePage extends StatefulWidget {
  const InvoiceEmployeePage({super.key});

  @override
  State<InvoiceEmployeePage> createState() => _InvoiceEmployeePageState();
}

class _InvoiceEmployeePageState extends State<InvoiceEmployeePage> {
  Map<String, dynamic>? _initialData;
  Future<InvoiceFormData>? _formData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_formData != null) return;
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is Map) {
      _initialData = Map<String, dynamic>.from(arguments);
    }
    _formData = _fetchInvoiceFormData();
  }

  Future<InvoiceFormData> _fetchInvoiceFormData() async {
    final categoriesFuture = context
        .read<CategoriesActions>()
        .getAllCategories();
    final suppliersFuture = context.read<SuppliersActions>().getAllSuppliers();
    final id = int.tryParse(_initialData?['id']?.toString() ?? '');
    final invoiceFuture = id == null
        ? Future<Receipt?>.value(null)
        : context.read<InvoicesActions>().getInvoice(id);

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

  void _retry() => setState(() => _formData = _fetchInvoiceFormData());

  @override
  Widget build(BuildContext context) => InvoiceFormPage(
    title: 'Smart Camera',
    formData: _formData!,
    initialData: _initialData,
    onRetry: _retry,
  );
}
