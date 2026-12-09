import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/expenses_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/view_models/expenses_list_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/receipt_list_skeleton.dart';
import 'package:provider/provider.dart';

class ExpensesListPage extends StatefulWidget {
  const ExpensesListPage({super.key, this.showEmployee = false});

  final bool showEmployee;

  @override
  State<ExpensesListPage> createState() => _ExpensesListPageState();
}

class _ExpensesListPageState extends State<ExpensesListPage> {
  late final ExpensesListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ExpensesListViewModel(
      expensesService: context.read<ExpensesService>(),
    )..loadExpenses();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) {
      final expenses = _viewModel.expenses;
      if (_viewModel.isLoading) return const ReceiptListSkeleton();

    if (expenses.isEmpty && _viewModel.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading expenses: ${_viewModel.error}'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _viewModel.loadExpenses,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _viewModel.loadExpenses,
        child: expenses.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('No expenses found.')),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: expenses.length + 1,
                itemBuilder: (context, index) {
                  if (index < expenses.length) {
                    final expense = expenses[index];
                    final employeeName = widget.showEmployee
                        ? _employeeName(expense.employee)
                        : null;
                    return ListTile(
                      title: Text(expense.supplier?.name ?? 'Unknown supplier'),
                      subtitle: Text(
                        employeeName == null
                            ? expense.date.toString()
                            : '${expense.date} · Employee: $employeeName',
                      ),
                      trailing: Text(expense.totalAmount.toStringAsFixed(2)),
                    );
                  }
                  if (_viewModel.isLoadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (_viewModel.error != null) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Could not load more expenses: ${_viewModel.error}',
                          ),
                          TextButton(
                            onPressed: () =>
                                _viewModel.loadExpenses(loadMore: true),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (!_viewModel.hasMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('No more expenses.')),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: OutlinedButton(
                        onPressed: () =>
                            _viewModel.loadExpenses(loadMore: true),
                        child: const Text('Display more'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
    },
  );
}

String? _employeeName(Map<String, dynamic>? employee) {
  if (employee == null) return null;
  final displayName = employee['display_name']?.toString().trim();
  if (displayName != null && displayName.isNotEmpty) return displayName;
  final name = employee['name']?.toString().trim();
  if (name != null && name.isNotEmpty) return name;
  final firstName = employee['firstname']?.toString().trim() ?? '';
  final lastName = employee['lastname']?.toString().trim() ?? '';
  final fullName = '$firstName $lastName'.trim();
  if (fullName.isNotEmpty) return fullName;
  return employee['email']?.toString();
}
