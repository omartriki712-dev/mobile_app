import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/vat_report_item.dart';
import 'package:mobile_app/services/vat_report_service.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

class VatScreenViewModel extends BaseViewModel {
  VatScreenViewModel({required VatReportService vatReportService})
    : _vatReportService = vatReportService;

  static const List<String> _reportTypes = ['monthly', 'semester', 'yearly'];

  final VatReportService _vatReportService;

  DateTime _selectedDate = DateTime.now();
  int _selectedIndex = 1;
  Future<List<VatReportItem>>? _vatFuture;

  DateTime get selectedDate => _selectedDate;
  int get selectedIndex => _selectedIndex;
  Future<List<VatReportItem>>? get vatFuture => _vatFuture;

  void loadVatReport() {
    final type = _reportTypes[_selectedIndex];
    _vatFuture = _vatReportService.getVatReport(
      type: type,
      year: _selectedDate.year,
      month: type == 'yearly' ? null : _selectedDate.month,
    );
    notifyStateChanged();
  }

  void selectPeriod(int index) {
    if (index < 0 || index >= _reportTypes.length) return;
    _selectedIndex = index;
    loadVatReport();
  }

  void selectDate(DateTime date) {
    if (date == _selectedDate) return;
    _selectedDate = date;
    loadVatReport();
  }
}
