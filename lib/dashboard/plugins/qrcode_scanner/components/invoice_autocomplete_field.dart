import 'package:material_ui/material_ui.dart';

class InvoiceAutocompleteField extends StatefulWidget {
  const InvoiceAutocompleteField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    this.onAddRequested,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final ValueChanged<String>? onAddRequested;
  final bool required;

  @override
  State<InvoiceAutocompleteField> createState() =>
      _InvoiceAutocompleteFieldState();
}

class _InvoiceAutocompleteFieldState extends State<InvoiceAutocompleteField> {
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
        Text(widget.label),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: RawAutocomplete<String>(
            textEditingController: widget.controller,
            focusNode: _focusNode,
            optionsBuilder: (textEditingValue) {
              final query = textEditingValue.text.trim().toLowerCase();
              if (query.isEmpty) return widget.options;
              final matches = widget.options
                  .where((option) => option.toLowerCase().contains(query))
                  .toList();
              if (matches.isEmpty && widget.onAddRequested != null) {
                return [textEditingValue.text];
              }
              return matches;
            },
            onSelected: (selection) => widget.controller.text = selection,
            displayStringForOption: (option) => option,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    onFieldSubmitted: (_) => onFieldSubmitted(),
                    validator: (value) {
                      if (widget.required &&
                          (value == null || value.trim().isEmpty)) {
                        return 'This field is required';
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
            optionsViewBuilder: (context, onSelected, _) {
              final query = widget.controller.text.trim();
              final matchingOptions = widget.options
                  .where(
                    (option) =>
                        option.toLowerCase().contains(query.toLowerCase()),
                  )
                  .toList();
              final showAddButton =
                  query.isNotEmpty &&
                  matchingOptions.isEmpty &&
                  widget.onAddRequested != null;

              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: matchingOptions.length + (showAddButton ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < matchingOptions.length) {
                        final option = matchingOptions[index];
                        return ListTile(
                          title: Text(option),
                          onTap: () => onSelected(option),
                        );
                      }

                      return ListTile(
                        leading: const Icon(
                          Icons.add_circle,
                          color: Colors.blue,
                        ),
                        title: Text(
                          'Add "$query"',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () => widget.onAddRequested!(query),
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
