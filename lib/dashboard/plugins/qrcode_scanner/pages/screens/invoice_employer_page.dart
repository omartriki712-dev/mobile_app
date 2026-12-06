import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoice_form_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/invoice_form_viewmodel.dart';
import 'package:provider/provider.dart';

class InvoiceEmployerPage extends StatefulWidget {
  const InvoiceEmployerPage({super.key});

  @override
  State<InvoiceEmployerPage> createState() => _InvoiceEmployerPageState();
}

class _InvoiceEmployerPageState extends State<InvoiceEmployerPage> {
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
      title: 'Invoice',
      formData: _viewModel!.formData,
      initialData: _viewModel!.initialData,
      onRetry: _viewModel!.retry,
    ),
  );
}
