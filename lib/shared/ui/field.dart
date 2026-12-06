import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/field_label.dart';

class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
    this.helperText,
    this.labelSpacing = 4,
    this.bottomSpacing = 12,
  });

  final String label;
  final Widget child;
  final bool required;
  final String? helperText;
  final double labelSpacing;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label: label, required: required),
          SizedBox(height: labelSpacing),
          child,
          if (helperText != null) ...[
            const SizedBox(height: 4),
            Text(helperText!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
