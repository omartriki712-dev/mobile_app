import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/edit_employee_view_model.dart';
import 'package:provider/provider.dart';

class EditEmployeeForm extends StatelessWidget {
  const EditEmployeeForm({
    super.key,
    required this.employee,
  });

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EditEmployeeViewModel>(
      create: (context) => EditEmployeeViewModel(
        employeesActions: context.read<EmployeesActions>(),
        employee: employee,
      ),
      child: const _EditEmployeeFormView(),
    );
  }
}

class _EditEmployeeFormView extends StatelessWidget {
  const _EditEmployeeFormView();

  Future<void> _submit(
    BuildContext context,
    EditEmployeeViewModel viewModel,
  ) async {
    final updated = await viewModel.submit();
    if (!updated || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Employee updated')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditEmployeeViewModel>();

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
            validator: _requiredField,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: viewModel.lastNameController,
            enabled: !viewModel.isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name'),
            validator: _requiredField,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: viewModel.phoneController,
            enabled: !viewModel.isSaving,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
            validator: _requiredField,
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: viewModel.hasAppAccess,
            onChanged: viewModel.isSaving ? null : viewModel.setHasAppAccess,
            title: const Text('Mobile app access'),
            subtitle: const Text('Allow this employee to sign in to the app'),
          ),
          const SizedBox(height: 24),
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
                  : const Text('Save changes'),
            ),
          ),
        ],
      ),
    );
  }
}

String? _requiredField(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  return null;
}
