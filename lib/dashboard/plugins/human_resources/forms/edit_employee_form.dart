import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:provider/provider.dart';

class EditEmployeeForm extends StatefulWidget {
  const EditEmployeeForm({
    super.key,
    required this.employee,
  });

  final Employee employee;

  @override
  State<EditEmployeeForm> createState() => _EditEmployeeFormState();
}

class _EditEmployeeFormState extends State<EditEmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late bool _hasAppAccess;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.employee.firstName,
    );
    _lastNameController = TextEditingController(text: widget.employee.lastName);
    _phoneController = TextEditingController(text: widget.employee.phone);
    _hasAppAccess = widget.employee.hasAccessToMobileApp;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await context.read<EmployeesActions>().updateEmployee(
        Employee(
          id: widget.employee.id,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          hasAccessToMobileApp: _hasAppAccess,
          invoiceCount: widget.employee.invoiceCount,
          imageUrl: widget.employee.imageUrl,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Employee updated')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not update employee: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _firstNameController,
            enabled: !_isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'First name'),
            validator: _requiredField,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lastNameController,
            enabled: !_isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name'),
            validator: _requiredField,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            enabled: !_isSaving,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
            validator: _requiredField,
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: _hasAppAccess,
            onChanged: _isSaving
                ? null
                : (value) => setState(() => _hasAppAccess = value),
            title: const Text('Mobile app access'),
            subtitle: const Text('Allow this employee to sign in to the app'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _isSaving ? null : _submit,
              child: _isSaving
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
