import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:provider/provider.dart';

class EmployerOnlyPage extends StatefulWidget {
  const EmployerOnlyPage({super.key, required this.child});

  final Widget child;

  @override
  State<EmployerOnlyPage> createState() => _EmployerOnlyPageState();
}

class _EmployerOnlyPageState extends State<EmployerOnlyPage> {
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
          return const Center(child: Text('Could not verify employer access.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data?.toLowerCase() != 'employer') {
          return const Center(
            child: Text('This page is available to employers only.'),
          );
        }
        return widget.child;
      },
    );
  }
}
