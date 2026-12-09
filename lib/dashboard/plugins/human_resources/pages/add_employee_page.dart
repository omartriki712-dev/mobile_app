import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/forms/add_employee_form.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/add_employee_page_view_model.dart';
import 'package:provider/provider.dart';

class AddEmployeePage extends StatelessWidget {
  const AddEmployeePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AddEmployeePageViewModel>(
      create: (context) => AddEmployeePageViewModel(
        departmentsActions: context.read<DepartmentsActions>(),
      )..loadDepartments(),
      child: const _AddEmployeePageView(),
    );
  }
}

class _AddEmployeePageView extends StatelessWidget {
  const _AddEmployeePageView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddEmployeePageViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Add employee')),
      body: Builder(
        builder: (context) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load departments: ${viewModel.error}'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: viewModel.loadDepartments,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (viewModel.departments.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Create a department before adding an employee.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return AddEmployeeForm(departments: viewModel.departments);
        },
      ),
    );
  }
}
