import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:provider/provider.dart';

class RoleBasedPage extends StatefulWidget {
  const RoleBasedPage({
    super.key,
    required this.employeePage,
    required this.employerPage,
  });

  final Widget employeePage;
  final Widget employerPage;

  @override
  State<RoleBasedPage> createState() => _RoleBasedPageState();
}

class _RoleBasedPageState extends State<RoleBasedPage> {
  late final Future<String?> _role;

  @override
  void initState() {
    super.initState();
    _role = _loadRole(context.read<AuthService>());
  }

  Future<String?> _loadRole(AuthService authService) async {
    final storedRole = await authService.getRole();
    if (storedRole != null && storedRole.isNotEmpty) return storedRole;
    final profile = await authService.getProfile();
    return profile['role']?.toString();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _role,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load your profile: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final role = snapshot.data?.toLowerCase();
        return role == 'admin' || role == 'employer'
            ? widget.employerPage
            : widget.employeePage;
      },
    );
  }
}
