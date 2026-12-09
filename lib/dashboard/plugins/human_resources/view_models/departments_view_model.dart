import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing department listing and search filtering.
class DepartmentsViewModel extends BaseViewModel {
  DepartmentsViewModel({required DepartmentsActions departmentsActions})
    : _departmentsActions = departmentsActions {
    searchController.addListener(_onSearchChanged);
  }

  final DepartmentsActions _departmentsActions;
  final searchController = TextEditingController();

  bool _isLoading = true;
  Object? _error;
  List<Department> _departments = const [];

  bool get isLoading => _isLoading;
  Object? get error => _error;
  String get query => searchController.text.trim().toLowerCase();

  List<Department> get filteredDepartments {
    final currentQuery = query;
    if (currentQuery.isEmpty) return _departments;
    return _departments
        .where(
          (department) => department.name.toLowerCase().contains(currentQuery),
        )
        .toList();
  }

  void _onSearchChanged() => notifyStateChanged();

  void clearSearch() {
    searchController.clear();
  }

  Future<void> loadDepartments() async {
    _isLoading = true;
    _error = null;
    notifyStateChanged();

    try {
      _departments = await _departmentsActions.getDepartments();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  Future<String?> deleteDepartment(Department department) async {
    try {
      await _departmentsActions.deleteDepartment(department.id);
      _departments = _departments
          .where((item) => item.id != department.id)
          .toList();
      notifyStateChanged();
      return null;
    } catch (error) {
      return 'Could not delete department: $error';
    }
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }
}
