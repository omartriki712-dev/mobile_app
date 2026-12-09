import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel loading, refreshing, and deleting employees.
class EmployeesViewModel extends BaseViewModel {
  EmployeesViewModel({required EmployeesActions employeesActions})
    : _employeesActions = employeesActions;

  final EmployeesActions _employeesActions;

  bool _isLoading = true;
  Object? _error;
  List<Employee> _employees = const [];

  bool get isLoading => _isLoading;
  Object? get error => _error;
  List<Employee> get employees => _employees;

  Future<void> loadEmployees() async {
    _isLoading = true;
    _error = null;
    notifyStateChanged();

    try {
      _employees = await _employeesActions.getEmployees();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyStateChanged();
    }
  }

  /// Deletes an employee and reloads the list. Returns `null` on success, or
  /// the error message on failure.
  Future<String?> deleteEmployee(Employee employee) async {
    try {
      await _employeesActions.deleteEmployee(employee.id);
      await loadEmployees();
      return null;
    } catch (error) {
      return 'Could not delete employee: $error';
    }
  }
}
