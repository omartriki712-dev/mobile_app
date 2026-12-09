import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart' show ChangeNotifier;

/// Tracks whether the backend is currently in maintenance mode by querying
/// the `/check_website_maintenance_mode` configuration endpoint.
class MaintenanceService with ChangeNotifier {
  final String configBaseUrl;
  final http.Client _httpClient;
  final Duration timeout;

  bool _isInMaintenance = false;
  bool _isChecking = false;
  String? _statusMessage;

  MaintenanceService({
    required this.configBaseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 8),
  }) : _httpClient = httpClient ?? http.Client();

  bool get isInMaintenance => _isInMaintenance;
  bool get isChecking => _isChecking;
  String? get statusMessage => _statusMessage;

  /// Resolves the config API base URL from an explicit value or falls back to
  /// `<origin>/api/config` derived from an existing service endpoint.
  static String resolveConfigBaseUrl({
    String? explicitConfigUrl,
    required String fallbackServiceUrl,
  }) {
    final trimmed = explicitConfigUrl?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return trimmed.replaceFirst(RegExp(r'/+$'), '');
    }
    final uri = Uri.parse(fallbackServiceUrl);
    return uri.resolve('/api/config').toString().replaceFirst(RegExp(r'/+$'), '');
  }

  /// Queries the backend maintenance status endpoint and updates state.
  ///
  /// Returns `true` when the backend reports maintenance mode is active (or
  /// responds with HTTP 503), and `false` when the app is available or when the
  /// server cannot be reached so offline workflows remain usable.
  Future<bool> checkMaintenanceMode({bool notify = true}) async {
    if (_isChecking) return _isInMaintenance;

    _isChecking = true;
    if (notify) {
      notifyListeners();
    }

    var nextState = false;
    try {
      final url = Uri.parse('$configBaseUrl/check_website_maintenance_mode');
      final response = await _httpClient
          .get(url, headers: const {'Accept': 'application/json'})
          .timeout(timeout);

      if (response.statusCode == 503) {
        nextState = true;
      } else if (response.statusCode == 200 && response.body.isNotEmpty) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          nextState = decoded['maintenance_mode'] == true;
        }
      }
    } catch (_) {
      nextState = false;
    }

    _isInMaintenance = nextState;
    if (!nextState) {
      _statusMessage = null;
    }
    _isChecking = false;
    notifyListeners();
    return _isInMaintenance;
  }

  /// Re-checks maintenance status from the maintenance screen and sets a
  /// user-facing message if maintenance is still active.
  Future<bool> refreshStatus() async {
    final active = await checkMaintenanceMode();
    if (active) {
      _statusMessage =
          'Maintenance is still in progress. Please try again in a moment.';
      notifyListeners();
    }
    return active;
  }

  /// Allows updating maintenance mode directly (e.g. on HTTP 503 responses).
  void setMaintenanceMode(bool value, {String? message}) {
    if (_isInMaintenance == value && _statusMessage == message) return;
    _isInMaintenance = value;
    _statusMessage = value ? message : null;
    notifyListeners();
  }
}
