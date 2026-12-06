import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/field.dart';
import 'package:mobile_app/shared/ui/input.dart';

class AutocompleteField<T extends Object> extends StatefulWidget {
  const AutocompleteField({
    super.key,
    required this.label,
    required this.optionsBuilder,
    required this.displayStringForOption,
    this.controller,
    this.required = false,
    this.requiredMessage = 'This field is required',
    this.validator,
    this.onSelected,
    this.optionsViewBuilder,
    this.hintText,
    this.decoration,
    this.bottomSpacing = 12,
  });

  final String label;
  final AutocompleteOptionsBuilder<T> optionsBuilder;
  final AutocompleteOptionToString<T> displayStringForOption;
  final TextEditingController? controller;
  final bool required;
  final String requiredMessage;
  final FormFieldValidator<String>? validator;
  final AutocompleteOnSelected<T>? onSelected;
  final AutocompleteOptionsViewBuilder<T>? optionsViewBuilder;
  final String? hintText;
  final InputDecoration? decoration;
  final double bottomSpacing;

  @override
  State<AutocompleteField<T>> createState() => _AutocompleteFieldState<T>();
}

class _AutocompleteFieldState<T extends Object>
    extends State<AutocompleteField<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Field(
      label: widget.label,
      required: widget.required,
      bottomSpacing: widget.bottomSpacing,
      child: RawAutocomplete<T>(
        textEditingController: widget.controller,
        focusNode: _focusNode,
        optionsBuilder: widget.optionsBuilder,
        displayStringForOption: widget.displayStringForOption,
        onSelected: widget.onSelected,
        optionsViewBuilder: widget.optionsViewBuilder ?? _buildOptions,
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
            TextFormField(
              controller: controller,
              focusNode: focusNode,
              onFieldSubmitted: (_) => onFieldSubmitted(),
              validator: (value) {
                if (widget.required &&
                    (value == null || value.trim().isEmpty)) {
                  return widget.requiredMessage;
                }
                return widget.validator?.call(value);
              },
              decoration: inputDecoration(
                decoration: widget.decoration,
                hintText: widget.hintText,
              ),
            ),
      ),
    );
  }

  Widget _buildOptions(
    BuildContext context,
    AutocompleteOnSelected<T> onSelected,
    Iterable<T> options,
  ) {
    final values = options.toList(growable: false);
    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: values.length,
          itemBuilder: (context, index) {
            final option = values[index];
            return ListTile(
              title: Text(widget.displayStringForOption(option)),
              onTap: () => onSelected(option),
            );
          },
        ),
      ),
    );
  }
}
