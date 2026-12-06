import 'package:material_ui/material_ui.dart';

class InvoiceDropdownField extends StatelessWidget {
  const InvoiceDropdownField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    this.placeholder = 'Select an option',
    this.onChanged,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final String placeholder;
  final ValueChanged<String?>? onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final selectedValue = options.contains(controller.text)
        ? controller.text
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: DropdownButtonFormField<String>(
            initialValue: selectedValue,
            isExpanded: true,
            hint: Text(
              placeholder,
              style: const TextStyle(color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
            items: options
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(value, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              controller.text = value ?? '';
              onChanged?.call(value);
            },
            validator: (value) {
              if (required && (value == null || value.isEmpty)) {
                return 'This field is required';
              }
              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[300],
              helperText: ' ',
              errorStyle: const TextStyle(height: 0.9, fontSize: 12),
              contentPadding: const EdgeInsets.symmetric(
                vertical: -1,
                horizontal: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(
              fontSize: 16,
              height: 0.5,
              color: Colors.black,
            ),
            dropdownColor: Colors.white,
            icon: const Icon(Icons.arrow_drop_down),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
