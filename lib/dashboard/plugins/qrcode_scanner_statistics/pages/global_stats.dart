import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/global_stats_skeleton.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/statistics_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/year_statistics.dart';
import 'package:mobile_app/shared/ui/charts/line_chart.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/currency_selection_dialog.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/components/stat_card.dart';
import 'package:provider/provider.dart';

const Color _ink = Color(0xFF172B4D);
const Color _muted = Color(0xFF62748A);
const Color _seriesTotalColor = Color(0xFF0866F5);
const Color _seriesNetColor = Color(0xFF2F9E44);
const Color _seriesVatColor = Color(0xFFE67700);

const List<String> _monthLabels = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const List<String> _monthTooltipLabels = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class GlobalStats extends StatefulWidget {
  const GlobalStats({
    super.key,
    required this.selectedYear,
    required this.onYearChanged,
    required this.availableYears,
    required this.isLoadingYears,
  });

  final int selectedYear;
  final ValueChanged<int?> onYearChanged;
  final List<int> availableYears;
  final bool isLoadingYears;

  @override
  State<GlobalStats> createState() => _GlobalStatsState();
}

class _GlobalStatsState extends State<GlobalStats> {
  YearStatistics _statistics = YearStatistics.empty(DateTime.now().year);
  List<double> _monthlyInvoiceCounts = List<double>.filled(12, 0);
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  @override
  void didUpdateWidget(GlobalStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear) _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final year = widget.selectedYear;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final statisticsFuture = context
          .read<StatisticsActions>()
          .getGlobalStatistics(year);
      final invoiceCountsFuture = context
          .read<InvoicesActions>()
          .getInvoiceCountsPerMonth(params: {'year': year});
      final data = await statisticsFuture;
      final invoiceCounts = await invoiceCountsFuture;
      final monthlyInvoiceCounts = List<double>.filled(12, 0);
      for (final count in invoiceCounts) {
        if (count.month < 1 || count.month > 12) {
          throw FormatException(
            'Expected invoice count month to be between 1 and 12; got ${count.month}.',
          );
        }
        monthlyInvoiceCounts[count.month - 1] = count.invoiceCount.toDouble();
      }
      if (!mounted) return;
      setState(() {
        _statistics = YearStatistics.fromMap(data, year: year);
        _monthlyInvoiceCounts = monthlyInvoiceCounts;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Error loading global statistics: $error');
      if (!mounted) return;
      setState(() {
        _statistics = YearStatistics.empty(year);
        _monthlyInvoiceCounts = List<double>.filled(12, 0);
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleExport(String type) async {
    final currency = await showCurrencySelectionDialog(context);
    if (currency == null || !mounted) return;
    try {
      final filePath = await context.read<StatisticsActions>().exportInvoices(
        currency,
        type,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Exported to: $filePath')));
    } catch (error) {
      debugPrint('Export failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $error')));
    }
  }

  Future<void> _pickYear() async {
    if (widget.availableYears.isEmpty) return;
    final year = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select year'),
        children: [
          for (final candidate in widget.availableYears)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, candidate),
              child: Text(candidate.toString()),
            ),
        ],
      ),
    );
    if (year != null) {
      widget.onYearChanged(year);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const GlobalStatsSkeleton();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Year overview',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: widget.isLoadingYears ? null : _pickYear,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF0866F5).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 15,
                        color: Color(0xFF0866F5),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.isLoadingYears
                            ? 'Loading…'
                            : widget.selectedYear.toString(),
                        style: const TextStyle(
                          color: Color(0xFF0866F5),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFF0866F5),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 76,
            child: _SummaryCards(statistics: _statistics),
          ),
          const SizedBox(height: 28),
          Text(
            'Invoices per month — ${_statistics.year}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Invoice count by month',
            style: TextStyle(fontSize: 11, color: _muted),
          ),
          const SizedBox(height: 14),
          if (_hasError)
            const _ChartNotice(
              icon: Icons.cloud_off_rounded,
              message: 'Could not load statistics. Check your connection.',
            )
          else if (!_monthlyInvoiceCounts.any((count) => count > 0))
            _ChartNotice(
              icon: Icons.insights_rounded,
              message: 'No invoices recorded in ${_statistics.year}.',
            )
          else
            GenericLineChart(
              xAxisLabels: _monthLabels,
              tooltipXLabels: _monthTooltipLabels,
              formatValue: (value) => value.toInt().toString(),
              series: [
                LineChartSeries(
                  label: 'Invoice count',
                  values: _monthlyInvoiceCounts,
                  color: _seriesTotalColor,
                ),
              ],
            ),
          const SizedBox(height: 28),
          _ExportButtons(onExport: _handleExport),
        ],
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.statistics});

  final YearStatistics statistics;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Total amount',
            amount: statistics.totalAmount,
            color: _seriesTotalColor,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'Net amount',
            amount: statistics.netAmount,
            color: _seriesNetColor,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            title: 'VAT',
            amount: statistics.vatAmount,
            color: _seriesVatColor,
          ),
        ),
      ],
    );
  }
}

class _ChartNotice extends StatelessWidget {
  const _ChartNotice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E3DA)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: _muted),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportButtons extends StatelessWidget {
  const _ExportButtons({required this.onExport});

  final Future<void> Function(String type) onExport;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => onExport('pdf'),
            icon: const Icon(Icons.picture_as_pdf, size: 18),
            label: const Text('Export PDF'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => onExport('excel'),
            icon: const Icon(Icons.table_chart, size: 18),
            label: const Text('Export Excel'),
          ),
        ),
      ],
    );
  }
}
