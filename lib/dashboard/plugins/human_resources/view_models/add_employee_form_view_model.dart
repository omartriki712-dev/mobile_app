import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee_create_request.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing controllers, selection state, and creation of an employee.
class AddEmployeeFormViewModel extends BaseViewModel {
  AddEmployeeFormViewModel({required EmployeesActions employeesActions})
    : _employeesActions = employeesActions;

  final EmployeesActions _employeesActions;

  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();

  int? _departmentId;
  bool _hasAppAccess = true;
  bool _isSaving = false;
  String? _error;

  int? get departmentId => _departmentId;
  bool get hasAppAccess => _hasAppAccess;
  bool get isSaving => _isSaving;
  String? get error => _error;

  void setDepartmentId(int? value) {
    if (_isSaving) return;
    _departmentId = value;
    notifyStateChanged();
  }

  void setHasAppAccess(bool value) {
    if (_isSaving) return;
    _hasAppAccess = value;
    notifyStateChanged();
  }

  Future<bool> submit() async {
    if (_isSaving || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }
    final departmentId = _departmentId;
    if (departmentId == null) return false;

    _isSaving = true;
    _error = null;
    notifyStateChanged();

    try {
      await _employeesActions.createEmployee(
        EmployeeCreateRequest(
          username: usernameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
          firstName: firstNameController.text.trim(),
          lastName: lastNameController.text.trim(),
          phone: phoneController.text.trim(),
          departmentId: departmentId,
          hasAccessToMobileApp: _hasAppAccess,
        ),
      );
      return true;
    } catch (error) {
      _error = 'Could not create employee: $error';
      return false;
    } finally {
      _isSaving = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
