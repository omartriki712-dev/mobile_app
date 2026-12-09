import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/department_form_view_model.dart';
import 'package:provider/provider.dart';

class DepartmentForm extends StatelessWidget {
  const DepartmentForm({
    super.key,
    this.department,
    required this.initialName,
  });

  final Department? department;
  final String initialName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DepartmentFormViewModel>(
      create: (context) => DepartmentFormViewModel(
        departmentsActions: context.read<DepartmentsActions>(),
        department: department,
        initialName: initialName,
      ),
      child: const _DepartmentFormView(),
    );
  }
}

class _DepartmentFormView extends StatelessWidget {
  const _DepartmentFormView();

  Future<void> _submit(
    BuildContext context,
    DepartmentFormViewModel viewModel,
  ) async {
    final saved = await viewModel.submit();
    if (!saved || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          viewModel.isEditing ? 'Department updated' : 'Department created',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DepartmentFormViewModel>();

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
            controller: viewModel.nameController,
            enabled: !viewModel.isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Department name'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a department name.'
                : null,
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
                  : Text(
                      viewModel.isEditing
                          ? 'Save changes'
                          : 'Create department',
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
