import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/chart_catalog_entry.dart';
import 'package:mobile_app/shared/ui/charts/chart_gallery_view_model.dart';

class ChartGalleryScreen extends StatefulWidget {
  const ChartGalleryScreen({super.key});

  @override
  State<ChartGalleryScreen> createState() => _ChartGalleryScreenState();
}

class _ChartGalleryScreenState extends State<ChartGalleryScreen> {
  late final ChartGalleryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChartGalleryViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final entries = _viewModel.entries;
        return Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          appBar: AppBar(title: const Text('Chart gallery')),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 620
                  ? 2
                  : 1;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explore chart types',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Browse seven chart families and 33 sample variations.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            onChanged: _viewModel.updateQuery,
                            decoration: InputDecoration(
                              hintText: 'Search chart types',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _viewModel.query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () =>
                                          _viewModel.updateQuery(''),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _ChartKindFilters(
                            selectedKind: _viewModel.selectedKind,
                            onSelected: _viewModel.selectKind,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (entries.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text('No chart types match your search.'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 158,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _ChartCatalogCard(entry: entries[index]),
                          childCount: entries.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ChartKindFilters extends StatelessWidget {
  const _ChartKindFilters({
    required this.selectedKind,
    required this.onSelected,
  });

  final ChartKind? selectedKind;
  final ValueChanged<ChartKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        FilterChip(
          label: const Text('All'),
          selected: selectedKind == null,
          onSelected: (_) => onSelected(null),
        ),
        for (final entry in ChartCatalogEntry.all)
          FilterChip(
            label: Text(entry.title.replaceFirst(' charts', '')),
            selected: selectedKind == entry.kind,
            onSelected: (_) =>
                onSelected(selectedKind == entry.kind ? null : entry.kind),
          ),
      ],
    );
  }
}

class _ChartCatalogCard extends StatelessWidget {
  const _ChartCatalogCard({required this.entry});

  final ChartCatalogEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(entry.icon, color: accent),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                entry.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              '${entry.sampleCount} ${entry.sampleCount == 1 ? 'sample' : 'samples'}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
