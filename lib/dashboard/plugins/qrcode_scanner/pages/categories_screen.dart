import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/services/category_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/categories_skeleton.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  static const _pageSizes = [10, 20, 50, 100];
  static const _aggregateAnnotations = {
    'total_amount': {'expenses__total_amount': 'sum'},
    'net_amount': {'expenses__net_amount': 'sum'},
    'vat': {'expenses__vat': 'sum'},
  };

  final _nameController = TextEditingController();
  late final CategoryService _categoryService;
  List<Category> _categories = [];
  int _pageSize = 10;
  int _currentPage = 1;
  int _total = 0;
  bool _hasNextPage = false;
  bool _isAdmin = false;
  bool _isLoading = true;
  Object? _error;

  int get _pageCount => _total == 0 ? 1 : (_total / _pageSize).ceil();

  @override
  void initState() {
    super.initState();
    _categoryService = context.read<CategoryService>();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories({int? page, bool refreshRole = false}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = context.read<AuthService>();
      if (refreshRole || _currentPage == 1) {
        final profile = await authService.getProfile();
        _isAdmin = profile['role']?.toString().toLowerCase() == 'admin';
      }

      final filter = <String, dynamic>{};
      final name = _nameController.text.trim();
      if (name.isNotEmpty) {
        filter['name'] = {
          'type': 'string',
          'operator': 'contains',
          'value': name,
        };
      }

      final requestedPage = page ?? _currentPage;
      final result = await _categoryService.getCategories(
        filter: filter,
        pageSize: _pageSize,
        currentPage: requestedPage,
        annotate: _isAdmin ? null : _aggregateAnnotations,
      );
      if (!mounted) return;
      setState(() {
        _categories = result.instances;
        _currentPage = requestedPage;
        _total = int.tryParse(result.totals['total']?.toString() ?? '') ?? 0;
        _hasNextPage = result.totals.containsKey('total')
            ? requestedPage * _pageSize < _total
            : result.instances.length == _pageSize;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _submitSearch() {
    _loadCategories(page: 1);
  }

  void _changePageSize(int? pageSize) {
    if (pageSize == null || pageSize == _pageSize) return;
    setState(() => _pageSize = pageSize);
    _loadCategories(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _categories.isEmpty) {
      return const CategoriesSkeleton();
    }

    if (_error != null && _categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading categories: $_error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _loadCategories(),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submitSearch(),
                    decoration: InputDecoration(
                      labelText: 'Search category name',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Search',
                        onPressed: _submitSearch,
                        icon: const Icon(Icons.arrow_forward),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Rows per page'),
                      const SizedBox(width: 12),
                      DropdownButton<int>(
                        value: _pageSize,
                        items: _pageSizes
                            .map(
                              (size) => DropdownMenuItem(
                                value: size,
                                child: Text('$size'),
                              ),
                            )
                            .toList(),
                        onChanged: _changePageSize,
                      ),
                      const Spacer(),
                      Text('Total: $_total'),
                    ],
                  ),
                ],
              ),
            ),
            if (_error != null)
              MaterialBanner(
                content: Text('Could not load categories: $_error'),
                actions: [
                  TextButton(
                    onPressed: () => _loadCategories(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _loadCategories(page: 1),
                child: _categories.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 180),
                          Center(child: Text('No Categories found')),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _categories.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          return ListTile(
                            leading: Text('${category.id ?? '-'}'),
                            title: Text(
                              category.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: _isAdmin
                                ? Text(category.slug ?? '')
                                : Text(
                                    'Total: ${_money(category.totalAmount)}  ·  VAT: ${_money(category.vat)}  ·  Net: ${_money(category.netAmount)}',
                                  ),
                          );
                        },
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 76),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: _currentPage > 1 && !_isLoading
                        ? () => _loadCategories(page: _currentPage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('Page $_currentPage of $_pageCount'),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: _hasNextPage && !_isLoading
                        ? () => _loadCategories(page: _currentPage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  if (_isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: () {},
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  String _money(double? value) => '\$${(value ?? 0).toStringAsFixed(2)}';
}
