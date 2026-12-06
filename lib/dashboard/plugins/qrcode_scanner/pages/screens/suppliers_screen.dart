import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/simple_crud_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/suppliers_screen_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/supplier_service.dart';
import 'package:mobile_app/shared/forms/input.dart';
import 'package:mobile_app/shared/forms/select.dart';
import 'package:provider/provider.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  static const _pageSizes = [10, 20, 50, 100];

  final _nameController = TextEditingController();
  late final SuppliersScreenViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SuppliersScreenViewModel(
      supplierService: context.read<SupplierService>(),
      authService: context.read<AuthService>(),
    );
    _viewModel.loadSuppliers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  List<SimpleCrudColumn<Supplier>> _buildColumns(bool isAdmin) {
    return [
      SimpleCrudColumn(
        label: 'ID',
        numeric: true,
        buildCell: (context, supplier) => Text('${supplier.id ?? '-'}'),
      ),
      SimpleCrudColumn(
        label: 'Name',
        buildCell: (context, supplier) => Text(supplier.name),
      ),
      SimpleCrudColumn(
        label: 'Slug',
        buildCell: (context, supplier) => Text(supplier.slug ?? ''),
      ),
      if (!isAdmin) ...[
        SimpleCrudColumn(
          label: 'Total Amount',
          numeric: true,
          buildCell: (context, supplier) => Text(_money(supplier.totalAmount)),
        ),
        SimpleCrudColumn(
          label: 'VAT',
          numeric: true,
          buildCell: (context, supplier) => Text(_money(supplier.vat)),
        ),
        SimpleCrudColumn(
          label: 'Net Amount',
          numeric: true,
          buildCell: (context, supplier) => Text(_money(supplier.netAmount)),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'List Suppliers',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Suppliers for the employees of the company',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SimpleCrudPage<Supplier>(
                  instances: _viewModel.suppliers,
                  total: _viewModel.total,
                  currentPage: _viewModel.currentPage,
                  pageSize: _viewModel.pageSize,
                  columns: _buildColumns(_viewModel.isAdmin),
                  notFoundMessage: 'No Suppliers found',
                  searchFields: [
                    InputField(
                      label: 'Supplier name',
                      controller: _nameController,
                      textInputAction: TextInputAction.search,
                      bottomSpacing: 0,
                    ),
                    SelectField<int>(
                      label: 'Page size',
                      value: _viewModel.pageSize,
                      options: [
                        for (final size in _pageSizes)
                          SelectOption(value: size, label: '$size'),
                      ],
                      onChanged: (pageSize) => _viewModel.changePageSize(
                        pageSize,
                        name: _nameController.text,
                      ),
                      bottomSpacing: 0,
                    ),
                  ],
                  onSearch: () => _viewModel.loadSuppliers(
                    page: 1,
                    name: _nameController.text,
                  ),
                  additionalActions: IconButton(
                    tooltip: 'Refresh suppliers',
                    onPressed: _viewModel.isLoading
                        ? null
                        : () => _viewModel.loadSuppliers(
                            page: 1,
                            name: _nameController.text,
                          ),
                    icon: const Icon(Icons.refresh),
                  ),
                  rowKey: (supplier) => supplier.id,
                  onPageChanged: (page) => _viewModel.loadSuppliers(
                    page: page,
                    name: _nameController.text,
                  ),
                  hasNextPage: _viewModel.hasNextPage,
                  isLoading: _viewModel.isLoading,
                  errorMessage: _viewModel.error == null
                      ? null
                      : 'Could not load suppliers: ${_viewModel.error}',
                  onRetry: () => _viewModel.loadSuppliers(
                    page: _viewModel.lastRequestedPage,
                    name: _nameController.text,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _money(double? value) => '\$${(value ?? 0).toStringAsFixed(2)}';
}
