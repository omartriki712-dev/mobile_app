import 'package:material_ui/material_ui.dart';

class MoneySceneIllustration extends StatelessWidget {
  const MoneySceneIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/image_2.png',
      fit: BoxFit.contain,
      alignment: Alignment.center,
      semanticLabel: 'Person holding a money bag beside cash and coin stacks',
    );
  }
}
