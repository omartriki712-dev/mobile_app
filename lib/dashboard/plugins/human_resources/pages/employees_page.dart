import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/employee.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/employees_view_model.dart';
import 'package:provider/provider.dart';

class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EmployeesViewModel>(
      create: (context) => EmployeesViewModel(
        employeesActions: context.read<EmployeesActions>(),
      )..loadEmployees(),
      child: const _EmployeesView(),
    );
  }
}

class _EmployeesView extends StatelessWidget {
  const _EmployeesView();

  Future<void> _deleteEmployee(
    BuildContext context,
    EmployeesViewModel viewModel,
    Employee employee,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text(
          'Delete ${employee.fullName}? Their invoices and expenses will also '
          'be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    final errorMessage = await viewModel.deleteEmployee(employee);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage ?? 'Employee deleted'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EmployeesViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(
            context,
          ).pushNamed('/dashboard/plugins/hr/employees/create');
          if (context.mounted) await viewModel.loadEmployees();
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add employee'),
      ),
      body: Builder(
        builder: (context) {
          if (viewModel.isLoading && viewModel.employees.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.people_outline_rounded,
                      size: 40,
                      color: Color(0xFF8A98A8),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load employees',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      viewModel.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF718096)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: viewModel.loadEmployees,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final employees = viewModel.employees;
          return RefreshIndicator(
            onRefresh: viewModel.loadEmployees,
            child: employees.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 140),
                      Icon(
                        Icons.people_outline_rounded,
                        size: 42,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(height: 12),
                      Center(child: Text('No employees found.')),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                    itemCount: employees.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) => _EmployeeCard(
                      employee: employees[index],
                      onDelete: () =>
                          _deleteEmployee(context, viewModel, employees[index]),
                      onTap: () async {
                        await Navigator.of(context).pushNamed(
                          '/dashboard/plugins/hr/employees/edit',
                          arguments: employees[index],
                        );
                        if (context.mounted) await viewModel.loadEmployees();
                      },
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.onTap,
    required this.onDelete,
  });

  final Employee employee;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final name = employee.fullName.isEmpty ? 'Employee' : employee.fullName;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF202A35),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Receipts entered',
                      style: TextStyle(color: Color(0xFF5380B5), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      constraints: const BoxConstraints(minWidth: 62),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7EDF5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        employee.invoiceCount.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF273444),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _EmployeeAvatar(employee: employee, name: name),
              IconButton(
                tooltip: 'Delete employee',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFBF4A4A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeAvatar extends StatelessWidget {
  const _EmployeeAvatar({required this.employee, required this.name});

  final Employee employee;
  final String name;

  @override
  Widget build(BuildContext context) {
    final imageUrl = employee.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 86,
        height: 78,
        color: const Color(0xFFF8E7D7),
        alignment: Alignment.center,
        child: imageUrl == null
            ? _initials(name)
            : Image.network(
                imageUrl,
                width: 86,
                height: 78,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _initials(name),
              ),
      ),
    );
  }

  Widget _initials(String name) {
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Text(
      initials.isEmpty ? '?' : initials,
      style: const TextStyle(
        color: Color(0xFF735744),
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
