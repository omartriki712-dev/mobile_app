import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/widgets/viewmodels/role_access_view_model.dart';
import 'package:provider/provider.dart';

class EmployerOnlyPage extends StatelessWidget {
  const EmployerOnlyPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoleAccessViewModel>(
      create: (context) =>
          RoleAccessViewModel(authService: context.read<AuthService>())
            ..loadRole(),
      child: _EmployerOnlyView(child: child),
    );
  }
}

class _EmployerOnlyView extends StatelessWidget {
  const _EmployerOnlyView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RoleAccessViewModel>();

    if (viewModel.error != null) {
      return const Center(child: Text('Could not verify employer access.'));
    }
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!viewModel.isEmployer) {
      return const Center(
        child: Text('This page is available to employers only.'),
      );
    }
    return child;
  }
}
