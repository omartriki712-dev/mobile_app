import 'package:material_ui/material_ui.dart';

class InvoiceCircleButton extends StatelessWidget {
  const InvoiceCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isPrimary ? 50 : 30,
      height: isPrimary ? 50 : 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPrimary ? Theme.of(context).primaryColor : Colors.grey[200],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isPrimary ? Colors.white : Colors.black,
          size: isPrimary ? 35 : 24,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
