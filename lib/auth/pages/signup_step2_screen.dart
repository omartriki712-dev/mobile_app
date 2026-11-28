import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/forms/signup_step2_form.dart';

class SignupStep2Screen extends StatelessWidget {
  const SignupStep2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final initialData = arguments is Map
        ? Map<String, dynamic>.from(arguments)
        : const <String, dynamic>{};
    return SignupStep2Form(initialData: initialData);
  }
}
