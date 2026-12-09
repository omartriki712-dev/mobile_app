import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel loading departments before showing the add-employee form.
class AddEmployeePageViewModel extends BaseViewModel {
  AddEmployeePageViewModel({required DepartmentsActions departmentsActions})
    : _departmentsActions = departmentsActions;

  final DepartmentsActions _departmentsActions;

  bool _isLoading = true;
  Object? _error;
  List<Department> _departments = const [];

  bool get isLoading => _isLoading;
  Object? get error => _error;
  List<Department> get departments => _departments;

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
}
