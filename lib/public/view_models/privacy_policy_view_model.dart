import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/schema/privacy_policy.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel loading and exposing the HTML privacy policy blocks.
class PrivacyPolicyViewModel extends BaseViewModel {
  PrivacyPolicyViewModel({required InvoiceApiRepository invoiceApiRepository})
    : _invoiceApiRepository = invoiceApiRepository;

  final InvoiceApiRepository _invoiceApiRepository;

  bool _isLoading = true;
  Object? _error;
  PrivacyPolicy? _privacyPolicy;

  bool get isLoading => _isLoading;
  Object? get error => _error;
  PrivacyPolicy? get privacyPolicy => _privacyPolicy;

  String get htmlContent =>
      _privacyPolicy?.blocks.map((b) => b.innerHTML).join('') ?? '';

  Future<void> loadPrivacyPolicy() async {
    _isLoading = true;
    _error = null;
    notifyStateChanged();

    try {
      _privacyPolicy = await _invoiceApiRepository.getPrivacyPolicy();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }
}
