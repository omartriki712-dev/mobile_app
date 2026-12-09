import 'package:mobile_app/services/maintenance_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel driving [MaintenanceScreen] retry state and service refresh.
class MaintenanceViewModel extends BaseViewModel {
  MaintenanceViewModel({
    MaintenanceService? maintenanceService,
    Future<void> Function()? onRetry,
  }) : _maintenanceService = maintenanceService,
       _onRetry = onRetry;

  final MaintenanceService? _maintenanceService;
  final Future<void> Function()? _onRetry;

  bool _isRetrying = false;

  bool get isRetrying => _isRetrying;

  bool get hasRetryAction => _onRetry != null || _maintenanceService != null;

  Future<void> retry({bool externalBusy = false}) async {
    if (_isRetrying || externalBusy) return;
    if (!hasRetryAction) return;

    _isRetrying = true;
    notifyStateChanged();
    try {
      if (_onRetry != null) {
        await _onRetry();
      } else {
        await _maintenanceService?.refreshStatus();
      }
    } finally {
      _isRetrying = false;
      notifyStateChanged();
    }
  }
}
