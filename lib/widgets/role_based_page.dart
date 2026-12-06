import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/widgets/viewmodels/role_access_view_model.dart';
import 'package:provider/provider.dart';

class RoleBasedPage extends StatelessWidget {
  const RoleBasedPage({
    super.key,
    required this.employeePage,
    required this.employerPage,
  });

  final Widget employeePage;
  final Widget employerPage;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RoleAccessViewModel>(
      create: (context) =>
          RoleAccessViewModel(authService: context.read<AuthService>())
            ..loadRole(),
      child: _RoleBasedView(
        employeePage: employeePage,
        employerPage: employerPage,
      ),
    );
  }
}

class _RoleBasedView extends StatelessWidget {
  const _RoleBasedView({
    required this.employeePage,
    required this.employerPage,
  });

  final Widget employeePage;
  final Widget employerPage;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RoleAccessViewModel>();

    if (viewModel.error != null) {
      return Center(
        child: Text('Could not load your profile: ${viewModel.error}'),
      );
    }
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return viewModel.isEmployerOrAdmin ? employerPage : employeePage;
  }
}
