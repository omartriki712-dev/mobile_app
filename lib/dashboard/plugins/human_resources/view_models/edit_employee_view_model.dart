import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing controllers and update submission for an existing employee.
class EditEmployeeViewModel extends BaseViewModel {
  EditEmployeeViewModel({
    required EmployeesActions employeesActions,
    required this.employee,
  }) : _employeesActions = employeesActions,
       firstNameController = TextEditingController(text: employee.firstName),
       lastNameController = TextEditingController(text: employee.lastName),
       phoneController = TextEditingController(text: employee.phone),
       _hasAppAccess = employee.hasAccessToMobileApp;

  final EmployeesActions _employeesActions;
  final Employee employee;

  final formKey = GlobalKey<FormState>();
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController phoneController;

  bool _hasAppAccess;
  bool _isSaving = false;
  String? _error;

  bool get hasAppAccess => _hasAppAccess;
  bool get isSaving => _isSaving;
  String? get error => _error;

  void setHasAppAccess(bool value) {
    if (_isSaving) return;
    _hasAppAccess = value;
    notifyStateChanged();
  }

  Future<bool> submit() async {
    if (_isSaving || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isSaving = true;
    _error = null;
    notifyStateChanged();

    try {
      await _employeesActions.updateEmployee(
        Employee(
          id: employee.id,
          firstName: firstNameController.text.trim(),
          lastName: lastNameController.text.trim(),
          phone: phoneController.text.trim(),
          hasAccessToMobileApp: _hasAppAccess,
          invoiceCount: employee.invoiceCount,
          imageUrl: employee.imageUrl,
        ),
      );
      return true;
    } catch (error) {
      _error = 'Could not update employee: $error';
      return false;
    } finally {
      _isSaving = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
