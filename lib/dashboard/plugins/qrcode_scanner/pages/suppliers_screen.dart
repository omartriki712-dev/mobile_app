import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/data/api/paginated_post_type_crud_manager.dart';
import 'package:provider/provider.dart';
import '../../../../services/supplier_service.dart';
import '../schema/supplier.dart';
import '../skeletons/categories_skeleton.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  static const int _pageSize = 10;

  final List<Supplier> _suppliers = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoading || _isLoadingMore || !_hasMore) return;
      setState(() {
        _isLoadingMore = true;
        _error = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isLoadingMore = false;
        _currentPage = 0;
        _hasMore = true;
        _error = null;
        _suppliers.clear();
      });
    }

    final requestedPage = loadMore ? _currentPage + 1 : 1;
    try {
      final service = context.read<SupplierService>();
      final PaginatedResult<Supplier> result = await service.getSuppliers(
        currentPage: requestedPage,
        pageSize: _pageSize,
      );
      if (!mounted) return;
      final total = int.tryParse(result.totals['total']?.toString() ?? '');
      setState(() {
        _suppliers.addAll(result.instances);
        _currentPage = requestedPage;
        _hasMore = total == null
            ? result.instances.length == _pageSize
            : requestedPage * _pageSize < total;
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
    if (_isLoading) return const CategoriesSkeleton();

    if (_suppliers.isEmpty && _error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error loading suppliers: $_error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadSuppliers,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSuppliers,
      child: _suppliers.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 180),
                Center(child: Text('No suppliers found.')),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8),
              itemCount: _suppliers.length + 1,
              separatorBuilder: (_, index) => index < _suppliers.length - 1
                  ? const Divider(height: 1)
                  : const SizedBox.shrink(),
              itemBuilder: (context, index) {
                if (index < _suppliers.length) {
                  final supplier = _suppliers[index];
                  return ListTile(
                    title: Text(
                      supplier.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Text(
                      '\$${supplier.totalAmount?.toStringAsFixed(2) ?? '0.00'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        fontSize: 16,
                      ),
                    ),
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
                        Text('Could not load more suppliers: $_error'),
                        TextButton(
                          onPressed: () => _loadSuppliers(loadMore: true),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                if (!_hasMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('No more suppliers.')),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () => _loadSuppliers(loadMore: true),
                      child: const Text('Display more'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
