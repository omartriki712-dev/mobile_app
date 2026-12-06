import 'package:material_ui/material_ui.dart';

class InvoiceAutocompleteField extends StatefulWidget {
  const InvoiceAutocompleteField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    required this.onAddRequested,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final VoidCallback onAddRequested;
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
              final query = textEditingValue.text.toLowerCase();
              if (query.isEmpty) return widget.options;
              return widget.options.where(
                (option) => option.toLowerCase().contains(query),
              );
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
            optionsViewBuilder: (context, onSelected, filteredOptions) {
              final query = widget.controller.text.trim();
              final exactMatch = filteredOptions.any(
                (option) => option.toLowerCase() == query.toLowerCase(),
              );
              final showAddButton = query.isNotEmpty && !exactMatch;

              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: filteredOptions.length + (showAddButton ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < filteredOptions.length) {
                        final option = filteredOptions.elementAt(index);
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
                        onTap: widget.onAddRequested,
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
