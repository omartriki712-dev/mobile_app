import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/departments_actions.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/schema/department.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/view_models/departments_view_model.dart';
import 'package:provider/provider.dart';

class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DepartmentsViewModel>(
      create: (context) => DepartmentsViewModel(
        departmentsActions: context.read<DepartmentsActions>(),
      )..loadDepartments(),
      child: const _DepartmentsView(),
    );
  }
}

class _DepartmentsView extends StatelessWidget {
  const _DepartmentsView();

  Future<void> _deleteDepartment(
    BuildContext context,
    DepartmentsViewModel viewModel,
    Department department,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete department?'),
        content: Text(
          'Delete ${department.name}? Employees in this department will also '
          'be deleted. This cannot be undone.',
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

    final errorMessage = await viewModel.deleteDepartment(department);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage ?? 'Department deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DepartmentsViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(
            context,
          ).pushNamed('/dashboard/plugins/hr/departments/create');
          if (context.mounted) await viewModel.loadDepartments();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add department'),
      ),
      body: Builder(
        builder: (context) {
          if (viewModel.isLoading && viewModel.filteredDepartments.isEmpty) {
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
                      Icons.apartment_rounded,
                      size: 40,
                      color: Color(0xFF8A98A8),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load departments',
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
                      onPressed: viewModel.loadDepartments,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final query = viewModel.query;
          final filteredDepartments = viewModel.filteredDepartments;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: TextField(
                  controller: viewModel.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search departments',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: viewModel.clearSearch,
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: viewModel.loadDepartments,
                  child: filteredDepartments.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 120),
                            Icon(
                              query.isEmpty
                                  ? Icons.apartment_rounded
                                  : Icons.search_off_rounded,
                              size: 42,
                              color: const Color(0xFF94A3B8),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                query.isEmpty
                                    ? 'No departments found.'
                                    : 'No matching departments.',
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filteredDepartments.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => _DepartmentCard(
                            department: filteredDepartments[index],
                            onDelete: () => _deleteDepartment(
                              context,
                              viewModel,
                              filteredDepartments[index],
                            ),
                            onTap: () async {
                              await Navigator.of(context).pushNamed(
                                '/dashboard/plugins/hr/departments/edit',
                                arguments: filteredDepartments[index],
                              );
                              if (context.mounted) {
                                await viewModel.loadDepartments();
                              }
                            },
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({
    required this.department,
    required this.onTap,
    required this.onDelete,
  });

  final Department department;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE8EDF2)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Color(0xFF0866F5),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      department.name.isEmpty
                          ? 'Unnamed department'
                          : department.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF202A35),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Department · #${department.id}',
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete department',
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
