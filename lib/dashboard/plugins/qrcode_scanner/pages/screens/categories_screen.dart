import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/simple_crud_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/categories_screen_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/category_service.dart';
import 'package:mobile_app/shared/forms/input.dart';
import 'package:mobile_app/shared/forms/select.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ListenableProvider<TextEditingController>(
        create: (_) => TextEditingController(),
        dispose: (_, controller) => controller.dispose(),
      ),
      ChangeNotifierProvider<CategoriesScreenViewModel>(
        create: (context) => CategoriesScreenViewModel(
          categoryService: context.read<CategoryService>(),
          authService: context.read<AuthService>(),
        )..loadCategories(),
      ),
    ],
    child: const _CategoriesScreenContent(),
  );
}

class _CategoriesScreenContent extends StatelessWidget {
  const _CategoriesScreenContent();

  static const _pageSizes = [10, 20, 50, 100];

  List<SimpleCrudColumn<Category>> _buildColumns(bool isAdmin) {
    return [
      SimpleCrudColumn(
        label: 'ID',
        numeric: true,
        buildCell: (context, category) => Text('${category.id ?? '-'}'),
      ),
      SimpleCrudColumn(
        label: 'Name',
        buildCell: (context, category) => Text(category.name),
      ),
      SimpleCrudColumn(
        label: 'Slug',
        buildCell: (context, category) => Text(category.slug ?? ''),
      ),
      if (!isAdmin) ...[
        SimpleCrudColumn(
          label: 'Total Amount',
          numeric: true,
          buildCell: (context, category) => Text(_money(category.totalAmount)),
        ),
        SimpleCrudColumn(
          label: 'VAT',
          numeric: true,
          buildCell: (context, category) => Text(_money(category.vat)),
        ),
        SimpleCrudColumn(
          label: 'Net Amount',
          numeric: true,
          buildCell: (context, category) => Text(_money(category.netAmount)),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoriesScreenViewModel>();
    final nameController = context.read<TextEditingController>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'List Categories',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Categories for the employees of the company',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SimpleCrudPage<Category>(
              instances: viewModel.categories,
              total: viewModel.total,
              currentPage: viewModel.currentPage,
              pageSize: viewModel.pageSize,
              columns: _buildColumns(viewModel.isAdmin),
              notFoundMessage: 'No Categories found',
              searchFields: [
                InputField(
                  label: 'Category name',
                  controller: nameController,
                  textInputAction: TextInputAction.search,
                  bottomSpacing: 0,
                ),
                SelectField<int>(
                  label: 'Page size',
                  value: viewModel.pageSize,
                  options: [
                    for (final size in _pageSizes)
                      SelectOption(value: size, label: '$size'),
                  ],
                  onChanged: (pageSize) => viewModel.changePageSize(
                    pageSize,
                    name: nameController.text,
                  ),
                  bottomSpacing: 0,
                ),
              ],
              onSearch: () =>
                  viewModel.loadCategories(page: 1, name: nameController.text),
              additionalActions: IconButton(
                tooltip: 'Refresh categories',
                onPressed: viewModel.isLoading
                    ? null
                    : () => viewModel.loadCategories(
                        page: 1,
                        name: nameController.text,
                      ),
                icon: const Icon(Icons.refresh),
              ),
              rowKey: (category) => category.id,
              onPageChanged: (page) => viewModel.loadCategories(
                page: page,
                name: nameController.text,
              ),
              hasNextPage: viewModel.hasNextPage,
              isLoading: viewModel.isLoading,
              errorMessage: viewModel.error == null
                  ? null
                  : 'Could not load categories: ${viewModel.error}',
              onRetry: () => viewModel.loadCategories(
                page: viewModel.lastRequestedPage,
                name: nameController.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _money(double? value) => '\$${(value ?? 0).toStringAsFixed(2)}';
}
