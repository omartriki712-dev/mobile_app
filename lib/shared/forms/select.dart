import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/field.dart';
import 'package:mobile_app/shared/ui/input.dart';

class SelectOption<T extends Object> {
  const SelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

class SelectField<T extends Object> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    this.required = false,
    this.requiredMessage = 'This field is required',
    this.validator,
    this.onChanged,
    this.hintText = 'Select an option',
    this.decoration,
    this.bottomSpacing = 12,
  });

  final String label;
  final List<SelectOption<T>> options;
  final T? value;
  final bool required;
  final String requiredMessage;
  final FormFieldValidator<T>? validator;
  final ValueChanged<T?>? onChanged;
  final String hintText;
  final InputDecoration? decoration;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final selectedValue = options.any((option) => option.value == value)
        ? value
        : null;

    return Field(
      label: label,
      required: required,
      bottomSpacing: bottomSpacing,
      child: DropdownButtonFormField<T>(
        key: ValueKey<T?>(selectedValue),
        initialValue: selectedValue,
        isExpanded: true,
        hint: Text(
          hintText,
          style: const TextStyle(color: Colors.grey),
          overflow: TextOverflow.ellipsis,
        ),
        items: options
            .map(
              (option) => DropdownMenuItem<T>(
                value: option.value,
                child: Text(option.label, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: (value) {
          if (required && value == null) return requiredMessage;
          return validator?.call(value);
        },
        decoration: inputDecoration(decoration: decoration),
        dropdownColor: Colors.white,
      ),
    );
  }
}
