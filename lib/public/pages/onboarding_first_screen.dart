import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/public/widgets/money_scene_illustration.dart';
import 'package:mobile_app/public/widgets/onboarding_page_layout.dart';

class OnboardingFirstScreen extends StatelessWidget {
  const OnboardingFirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const OnboardingPageLayout(
      stepLabel: 'Onboarding-1',
      illustration: MoneySceneIllustration(),
      title: 'Paying for Everything is\nEasy and Convenient',
      description:
          'Built-in Fingerprint, face recognition\nand more, keeping you completely safe',
      pageIndex: 0,
      nextRoute: '/onboarding/security',
    );
  }
}
