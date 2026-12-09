import 'package:flutter/foundation.dart' show debugPrint;
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/statistics_actions.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

class StatisticsScreenViewModel extends BaseViewModel {
  StatisticsScreenViewModel({required StatisticsActions statisticsActions})
    : _statisticsActions = statisticsActions;

  final StatisticsActions _statisticsActions;

  int _selectedYear = DateTime.now().year;
  List<int> _availableYears = const [];
  bool _isLoadingYears = true;

  int get selectedYear => _selectedYear;
  List<int> get availableYears => _availableYears;
  bool get isLoadingYears => _isLoadingYears;

  Future<void> loadAvailableYears() async {
    try {
      final years = await _statisticsActions.getYearsWithData();
      if (isDisposed) return;
      _availableYears = years;
      if (years.isNotEmpty && !years.contains(_selectedYear)) {
        _selectedYear = years.first;
      }
    } catch (error) {
      debugPrint('Error loading years: $error');
      if (isDisposed) return;
      _availableYears = [DateTime.now().year];
    }
    _isLoadingYears = false;
    notifyStateChanged();
  }

  void selectYear(int? year) {
    if (year == null || year == _selectedYear) return;
    _selectedYear = year;
    notifyStateChanged();
  }
}
