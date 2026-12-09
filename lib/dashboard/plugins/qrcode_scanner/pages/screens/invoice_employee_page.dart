import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/forms/invoice_form.dart';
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
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Smart Camera'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<InvoiceFormData>(
        future: _viewModel!.formData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load invoice form data: ${snapshot.error}',
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _viewModel!.retry,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.requireData;
          return InvoiceEmployeeForm(
            categories: data.categories,
            suppliers: data.suppliers,
            initialInvoice: data.invoice,
            initialData: data.invoice == null ? _viewModel!.initialData : null,
          );
        },
      ),
    ),
  );
}
