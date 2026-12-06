import 'package:material_ui/material_ui.dart';

class VatPeriodSelector extends StatelessWidget {
  const VatPeriodSelector({
    super.key,
    required this.selectedIndex,
    required this.onPressed,
  });

  final int selectedIndex;
  final ValueChanged<int> onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ToggleButtons(
        isSelected: [
          selectedIndex == 0,
          selectedIndex == 1,
          selectedIndex == 2,
        ],
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(10),
        selectedColor: const Color(0xFF0052FF),
        color: const Color(0xFF6B7280),
        fillColor: Colors.white,
        renderBorder: false,
        constraints: BoxConstraints.expand(
          width: (MediaQuery.of(context).size.width - 48) / 3,
          height: 48,
        ),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Monthly'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Semester'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Per Year'),
          ),
        ],
      ),
    );
  }
}
