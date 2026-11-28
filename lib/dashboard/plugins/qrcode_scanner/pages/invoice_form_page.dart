import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/forms/invoice_form.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';

class InvoiceFormPage extends StatelessWidget {
  const InvoiceFormPage({
    super.key,
    required this.title,
    required this.formData,
    required this.onRetry,
    this.initialData,
  });

  final String title;
  final Future<InvoiceFormData> formData;
  final VoidCallback onRetry;
  final Map<String, dynamic>? initialData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(title),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<InvoiceFormData>(
        future: formData,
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
                    Text('Could not load invoice form data: ${snapshot.error}'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: onRetry,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.requireData;
          return InvoiceForm(
            categories: data.categories,
            suppliers: data.suppliers,
            initialInvoice: data.invoice,
            initialData: data.invoice == null ? initialData : null,
          );
        },
      ),
    );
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
