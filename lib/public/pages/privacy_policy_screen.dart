import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/schema/privacy_policy.dart';
import 'package:mobile_app/widgets/html_renderer.dart';
import 'package:provider/provider.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  final bool showAppBar;
  const PrivacyPolicyScreen({super.key, this.showAppBar = false});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late Future<PrivacyPolicy> _privacyPolicyFuture;

  @override
  void initState() {
    super.initState();
    _privacyPolicyFuture = context
        .read<InvoiceApiRepository>()
        .getPrivacyPolicy();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Privacy Policy'))
          : null,
      body: FutureBuilder<PrivacyPolicy>(
        future: _privacyPolicyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data found'));
          }

          final privacyPolicy = snapshot.data!;
          final htmlContent = privacyPolicy.blocks
              .map((b) => b.innerHTML)
              .join('');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: HtmlRenderer(html: htmlContent),
          );
        },
      ),
    );
  }
}
