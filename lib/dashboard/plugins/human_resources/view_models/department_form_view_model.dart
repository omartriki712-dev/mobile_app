import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

/// ViewModel managing department create/edit form state and submission.
class DepartmentFormViewModel extends BaseViewModel {
  DepartmentFormViewModel({
    required DepartmentsActions departmentsActions,
    this.department,
    required String initialName,
  }) : _departmentsActions = departmentsActions,
       nameController = TextEditingController(text: initialName);

  final DepartmentsActions _departmentsActions;
  final Department? department;

  final formKey = GlobalKey<FormState>();
  final TextEditingController nameController;

  bool _isSaving = false;
  String? _error;

  bool get isSaving => _isSaving;
  String? get error => _error;
  bool get isEditing => department != null;

  Future<bool> submit() async {
    if (_isSaving || !(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isSaving = true;
    _error = null;
    notifyStateChanged();

    try {
      final name = nameController.text.trim();
      final existing = department;
      if (existing == null) {
        await _departmentsActions.createDepartment(name);
      } else {
        await _departmentsActions.updateDepartment(
          Department(id: existing.id, name: name),
        );
      }
      return true;
    } catch (error) {
      _error = 'Could not save department: $error';
      return false;
    } finally {
      _isSaving = false;
      notifyStateChanged();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
