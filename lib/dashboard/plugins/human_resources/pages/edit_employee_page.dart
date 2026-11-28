import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/forms/edit_employee_form.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';

class EditEmployeePage extends StatelessWidget {
  const EditEmployeePage({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit employee')),
      body: EditEmployeeForm(employee: employee),
    );
  }
}
