import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/public/view_models/privacy_policy_view_model.dart';
import 'package:mobile_app/widgets/html_renderer.dart';
import 'package:provider/provider.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final bool showAppBar;
  const PrivacyPolicyScreen({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PrivacyPolicyViewModel>(
      create: (context) => PrivacyPolicyViewModel(
        invoiceApiRepository: context.read<InvoiceApiRepository>(),
      )..loadPrivacyPolicy(),
      child: _PrivacyPolicyView(showAppBar: showAppBar),
    );
  }
}

class _PrivacyPolicyView extends StatelessWidget {
  const _PrivacyPolicyView({required this.showAppBar});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PrivacyPolicyViewModel>();

    return Scaffold(
      appBar: showAppBar ? AppBar(title: const Text('Privacy Policy')) : null,
      body: Builder(
        builder: (context) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.error != null) {
            return Center(child: Text('Error: ${viewModel.error}'));
          }
          if (viewModel.privacyPolicy == null) {
            return const Center(child: Text('No data found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: HtmlRenderer(html: viewModel.htmlContent),
          );
        },
      ),
    );
  }
}
