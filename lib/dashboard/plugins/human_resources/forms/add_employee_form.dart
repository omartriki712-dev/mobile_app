import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/add_employee_form_view_model.dart';
import 'package:provider/provider.dart';

class AddEmployeeForm extends StatelessWidget {
  const AddEmployeeForm({
    super.key,
    required this.departments,
  });

  final List<Department> departments;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AddEmployeeFormViewModel>(
      create: (context) => AddEmployeeFormViewModel(
        employeesActions: context.read<EmployeesActions>(),
      ),
      child: _AddEmployeeFormView(departments: departments),
    );
  }
}

class _AddEmployeeFormView extends StatelessWidget {
  const _AddEmployeeFormView({required this.departments});

  final List<Department> departments;

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  Future<void> _submit(
    BuildContext context,
    AddEmployeeFormViewModel viewModel,
  ) async {
    final created = await viewModel.submit();
    if (!created || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Employee created')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddEmployeeFormViewModel>();

    return Form(
      key: viewModel.formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (viewModel.error != null) ...[
            Text(viewModel.error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: viewModel.firstNameController,
            enabled: !viewModel.isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'First name'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: viewModel.lastNameController,
            enabled: !viewModel.isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: viewModel.phoneController,
            enabled: !viewModel.isSaving,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: viewModel.departmentId,
            decoration: const InputDecoration(labelText: 'Department'),
            items: departments
                .map(
                  (department) => DropdownMenuItem<int>(
                    value: department.id,
                    child: Text(department.name),
                  ),
                )
                .toList(),
            onChanged: viewModel.isSaving ? null : viewModel.setDepartmentId,
            validator: (value) => value == null ? 'Choose a department.' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: viewModel.usernameController,
            enabled: !viewModel.isSaving,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Username'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: viewModel.emailController,
            enabled: !viewModel.isSaving,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) {
              final requiredError = _required(value);
              if (requiredError != null) return requiredError;
              if (!RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(value!.trim())) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: viewModel.passwordController,
            enabled: !viewModel.isSaving,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Temporary password'),
            validator: (value) {
              final requiredError = _required(value);
              if (requiredError != null) return requiredError;
              if (value!.length < 8) return 'Use at least 8 characters.';
              return null;
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: viewModel.hasAppAccess,
            onChanged: viewModel.isSaving ? null : viewModel.setHasAppAccess,
            title: const Text('Mobile app access'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () => _submit(context, viewModel),
              child: viewModel.isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create employee'),
            ),
          ),
        ],
      ),
    );
  }
}
