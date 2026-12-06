import 'package:mobile_app/shared/ui/charts/chart_catalog_entry.dart';
import 'package:mobile_app/viewmodels/base_view_model.dart';

class ChartGalleryViewModel extends BaseViewModel {
  String _query = '';
  ChartKind? _selectedKind;

  String get query => _query;
  ChartKind? get selectedKind => _selectedKind;

  List<ChartCatalogEntry> get entries {
    final normalizedQuery = _query.trim().toLowerCase();
    return ChartCatalogEntry.all
        .where((entry) {
          final matchesKind =
              _selectedKind == null || entry.kind == _selectedKind;
          final matchesQuery =
              normalizedQuery.isEmpty ||
              entry.title.toLowerCase().contains(normalizedQuery) ||
              entry.description.toLowerCase().contains(normalizedQuery);
          return matchesKind && matchesQuery;
        })
        .toList(growable: false);
  }

  void updateQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyStateChanged();
  }

  void selectKind(ChartKind? kind) {
    if (_selectedKind == kind) return;
    _selectedKind = kind;
    notifyStateChanged();
  }
}
