import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/field.dart';

class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.required = false,
    this.requiredMessage = 'This field is required',
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.onTap,
    this.onChanged,
    this.validator,
    this.decoration,
    this.helperText,
    this.bottomSpacing = 12,
  }) : assert(controller == null || initialValue == null);

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final bool required;
  final String requiredMessage;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final InputDecoration? decoration;
  final String? helperText;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Field(
      label: label,
      required: required,
      helperText: helperText,
      bottomSpacing: bottomSpacing,
      child: TextFormField(
        controller: controller,
        initialValue: initialValue,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        obscureText: obscureText,
        readOnly: readOnly,
        enabled: enabled,
        maxLines: obscureText ? 1 : maxLines,
        inputFormatters: inputFormatters,
        onTap: onTap,
        onChanged: onChanged,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return requiredMessage;
          }
          return validator?.call(value);
        },
        decoration: inputDecoration(
          decoration: decoration,
          hintText: hintText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

InputDecoration inputDecoration({
  InputDecoration? decoration,
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return decoration ??
      InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.grey[300],
        errorStyle: const TextStyle(height: 0.9, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 18,
        ),
      );
}
