import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/public/widgets/onboarding_page_layout.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingPageLayout(
      stepLabel: 'Onboarding-2',
      illustration: Image.asset(
        'assets/images/image.png',
        fit: BoxFit.contain,
        semanticLabel: 'Secure invoice and statistics platform',
      ),
      title: 'The most secure\nplatform for statistics',
      description:
          'Built-in Fingerprint, face recognition\nand more, keeping you completely safe',
      pageIndex: 1,
      nextRoute: '/auth/login',
    );
  }
}
