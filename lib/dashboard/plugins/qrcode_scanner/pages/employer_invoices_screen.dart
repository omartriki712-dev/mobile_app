import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/invoices_list_page.dart';

class EmployerInvoicesScreen extends InvoicesListPage {
  const EmployerInvoicesScreen({super.key})
    : super(
        editRoute: '/dashboard/plugins/qrcode_scanner/invoice/employer',
        showEmployee: true,
      );
}
