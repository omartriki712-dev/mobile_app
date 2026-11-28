import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee_create_request.dart';
import 'package:provider/provider.dart';

class AddEmployeeForm extends StatefulWidget {
  const AddEmployeeForm({
    super.key,
    required this.departments,
  });

  final List<Department> departments;

  @override
  State<AddEmployeeForm> createState() => _AddEmployeeFormState();
}

class _AddEmployeeFormState extends State<AddEmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  int? _departmentId;
  bool _hasAppAccess = true;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final departmentId = _departmentId;
    if (departmentId == null) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await context.read<EmployeesActions>().createEmployee(
        EmployeeCreateRequest(
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          departmentId: departmentId,
          hasAccessToMobileApp: _hasAppAccess,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Employee created')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not create employee: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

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
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _lastNameController,
            enabled: !_isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Last name'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phoneController,
            enabled: !_isSaving,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: _departmentId,
            decoration: const InputDecoration(labelText: 'Department'),
            items: widget.departments
                .map(
                  (department) => DropdownMenuItem<int>(
                    value: department.id,
                    child: Text(department.name),
                  ),
                )
                .toList(),
            onChanged: _isSaving
                ? null
                : (value) => setState(() => _departmentId = value),
            validator: (value) => value == null ? 'Choose a department.' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _usernameController,
            enabled: !_isSaving,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Username'),
            validator: _required,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            enabled: !_isSaving,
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
            controller: _passwordController,
            enabled: !_isSaving,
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
            value: _hasAppAccess,
            onChanged: _isSaving
                ? null
                : (value) => setState(() => _hasAppAccess = value),
            title: const Text('Mobile app access'),
          ),
          const SizedBox(height: 18),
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
                  : const Text('Create employee'),
            ),
          ),
        ],
      ),
    );
  }
}
