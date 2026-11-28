import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/forms/department_form.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';

class DepartmentFormPage extends StatelessWidget {
  const DepartmentFormPage({super.key, this.department});

  final Department? department;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          department == null ? 'Add department' : 'Edit department',
        ),
      ),
      body: DepartmentForm(
        department: department,
        initialName: department?.name ?? '',
      ),
    );
  }
}
