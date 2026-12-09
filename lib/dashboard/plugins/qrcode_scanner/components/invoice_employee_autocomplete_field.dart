import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';

class InvoiceEmployeeAutocompleteField extends StatefulWidget {
  const InvoiceEmployeeAutocompleteField({
    super.key,
    required this.controller,
    required this.employees,
    required this.selectedEmployeeId,
    required this.onChanged,
    required this.onSelected,
    this.required = false,
  });

  final TextEditingController controller;
  final List<Employee> employees;
  final int? selectedEmployeeId;
  final ValueChanged<String> onChanged;
  final ValueChanged<Employee> onSelected;
  final bool required;

  @override
  State<InvoiceEmployeeAutocompleteField> createState() =>
      _InvoiceEmployeeAutocompleteFieldState();
}

class _InvoiceEmployeeAutocompleteFieldState
    extends State<InvoiceEmployeeAutocompleteField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Employee'),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: RawAutocomplete<Employee>(
            textEditingController: widget.controller,
            focusNode: _focusNode,
            displayStringForOption: _employeeLabel,
            optionsBuilder: (textEditingValue) {
              final query = textEditingValue.text.trim().toLowerCase();
              if (query.isEmpty) return widget.employees;
              return widget.employees.where(
                (employee) =>
                    _employeeLabel(employee).toLowerCase().contains(query),
              );
            },
            onSelected: (employee) {
              widget.controller.text = _employeeLabel(employee);
              widget.onSelected(employee);
            },
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    onChanged: widget.onChanged,
                    onFieldSubmitted: (_) => onFieldSubmitted(),
                    validator: (value) {
                      if (widget.required &&
                          widget.selectedEmployeeId == null) {
                        return value == null || value.trim().isEmpty
                            ? 'This field is required'
                            : 'Select an employee from the suggestions';
                      }
                      return null;
                    },
                    style: const TextStyle(height: 0.7),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[300],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 18,
                      ),
                    ),
                  );
                },
            optionsViewBuilder: (context, onSelected, options) {
              final employees = options.take(8).toList();
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final employee = employees[index];
                      return ListTile(
                        title: Text(_employeeLabel(employee)),
                        onTap: () => onSelected(employee),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

String _employeeLabel(Employee employee) =>
    employee.fullName.isEmpty ? 'Employee #${employee.id}' : employee.fullName;
