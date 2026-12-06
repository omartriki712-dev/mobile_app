import 'package:material_ui/material_ui.dart';

class SimpleCrudColumn<T> {
  const SimpleCrudColumn({
    required this.label,
    required this.buildCell,
    this.numeric = false,
  });

  final String label;
  final Widget Function(BuildContext context, T instance) buildCell;
  final bool numeric;
}

class SimpleCrudPage<T> extends StatefulWidget {
  const SimpleCrudPage({
    super.key,
    required this.instances,
    required this.total,
    required this.currentPage,
    required this.pageSize,
    required this.columns,
    required this.notFoundMessage,
    this.searchFields = const [],
    this.onSearch,
    this.additionalActions,
    this.rowActionsBuilder,
    this.rowKey,
    this.onPageChanged,
    this.hasNextPage,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  }) : assert(total >= 0),
       assert(pageSize > 0),
       assert(currentPage > 0),
       assert(columns.length > 0);

  final List<T> instances;
  final int total;
  final int currentPage;
  final int pageSize;
  final List<SimpleCrudColumn<T>> columns;
  final String notFoundMessage;
  final List<Widget> searchFields;
  final VoidCallback? onSearch;
  final Widget? additionalActions;
  final Widget Function(BuildContext context, T instance)? rowActionsBuilder;
  final Object? Function(T instance)? rowKey;
  final ValueChanged<int>? onPageChanged;
  final bool? hasNextPage;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  State<SimpleCrudPage<T>> createState() => _SimpleCrudPageState<T>();
}

class _SimpleCrudPageState<T> extends State<SimpleCrudPage<T>> {
  final _searchFormKey = GlobalKey<FormState>();

  int get _pageCount =>
      widget.total == 0 ? 1 : (widget.total / widget.pageSize).ceil();

  bool get _hasNextPage =>
      widget.hasNextPage ?? widget.currentPage < _pageCount;

  void _submitSearch() {
    if (_searchFormKey.currentState?.validate() ?? true) {
      widget.onSearch?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasActions = widget.rowActionsBuilder != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _searchFormKey,
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final field in widget.searchFields)
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 180,
                        maxWidth: 280,
                      ),
                      child: field,
                    ),
                  IconButton(
                    tooltip: 'Search',
                    onPressed: widget.onSearch == null ? null : _submitSearch,
                    icon: const Icon(Icons.search),
                  ),
                  if (widget.additionalActions != null)
                    widget.additionalActions!,
                ],
              ),
            ),
          ),
          if (widget.errorMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: theme.colorScheme.errorContainer,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.errorMessage!,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                  if (widget.onRetry != null)
                    TextButton(
                      onPressed: widget.onRetry,
                      child: const Text('Retry'),
                    ),
                ],
              ),
            ),
          Expanded(
            child: widget.isLoading
                ? const Center(child: CircularProgressIndicator())
                : widget.instances.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        widget.notFoundMessage,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          for (final column in widget.columns)
                            DataColumn(
                              numeric: column.numeric,
                              label: Text(
                                column.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          if (hasActions)
                            DataColumn(
                              label: Text(
                                'Actions',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                        rows: [
                          for (
                            var index = 0;
                            index < widget.instances.length;
                            index++
                          )
                            _buildRow(
                              context,
                              widget.instances[index],
                              index,
                              hasActions,
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${widget.instances.length} of ${widget.total}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  'Page ${widget.currentPage} of $_pageCount',
                  style: theme.textTheme.bodySmall,
                ),
                IconButton(
                  tooltip: 'Previous page',
                  onPressed:
                      widget.currentPage > 1 &&
                          widget.onPageChanged != null &&
                          !widget.isLoading
                      ? () => widget.onPageChanged?.call(widget.currentPage - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Next page',
                  onPressed:
                      _hasNextPage &&
                          widget.onPageChanged != null &&
                          !widget.isLoading
                      ? () => widget.onPageChanged?.call(widget.currentPage + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildRow(
    BuildContext context,
    T instance,
    int index,
    bool hasActions,
  ) {
    final key = widget.rowKey?.call(instance) ?? index;
    return DataRow(
      key: ValueKey<Object?>(key),
      cells: [
        for (final column in widget.columns)
          DataCell(column.buildCell(context, instance)),
        if (hasActions) DataCell(widget.rowActionsBuilder!(context, instance)),
      ],
    );
  }
}
