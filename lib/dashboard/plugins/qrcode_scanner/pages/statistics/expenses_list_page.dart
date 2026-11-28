import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/expenses_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/expense_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/expense.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/receipt_list_skeleton.dart';
import 'package:provider/provider.dart';

class ExpensesListPage extends StatefulWidget {
  const ExpensesListPage({super.key, this.showEmployee = false});

  final bool showEmployee;

  @override
  State<ExpensesListPage> createState() => _ExpensesListPageState();
}

class _ExpensesListPageState extends State<ExpensesListPage> {
  static const int _pageSize = 10;

  final List<Expense> _expenses = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoadingMore || _isLoading || !_hasMore) return;
      setState(() {
        _isLoadingMore = true;
        _error = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isLoadingMore = false;
        _error = null;
        _currentPage = 0;
        _hasMore = true;
        _expenses.clear();
      });
    }

    final requestedPage = loadMore ? _currentPage + 1 : 1;
    try {
      final service = context.read<ExpensesService>();
      final ExpensePage page = await service.getExpenses(
        page: requestedPage,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      setState(() {
        _expenses.addAll(page.items);
        _currentPage = page.currentPage;
        _hasMore = page.hasMore;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const ReceiptListSkeleton();

    if (_expenses.isEmpty && _error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading expenses: $_error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadExpenses,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadExpenses,
        child: _expenses.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('No expenses found.')),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _expenses.length + 1,
                itemBuilder: (context, index) {
                  if (index < _expenses.length) {
                    final expense = _expenses[index];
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
                  if (_isLoadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (_error != null) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Could not load more expenses: $_error'),
                          TextButton(
                            onPressed: () => _loadExpenses(loadMore: true),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (!_hasMore) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('No more expenses.')),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: OutlinedButton(
                        onPressed: () => _loadExpenses(loadMore: true),
                        child: const Text('Display more'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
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
