import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoice_form_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/invoice_form_viewmodel.dart';
import 'package:provider/provider.dart';

class InvoiceEmployeePage extends StatefulWidget {
  const InvoiceEmployeePage({super.key});

  @override
  State<InvoiceEmployeePage> createState() => _InvoiceEmployeePageState();
}

class _InvoiceEmployeePageState extends State<InvoiceEmployeePage> {
  InvoiceFormPageViewModel? _viewModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_viewModel != null) return;
    final arguments = ModalRoute.of(context)?.settings.arguments;
    _viewModel = InvoiceFormPageViewModel(
      categoriesActions: context.read(),
      suppliersActions: context.read(),
      invoicesActions: context.read(),
      initialData: arguments is Map
          ? Map<String, dynamic>.from(arguments)
          : null,
    );
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel!,
    builder: (context, _) => InvoiceFormPage(
      title: 'Smart Camera',
      formData: _viewModel!.formData,
      initialData: _viewModel!.initialData,
      onRetry: _viewModel!.retry,
    ),
  );
}
