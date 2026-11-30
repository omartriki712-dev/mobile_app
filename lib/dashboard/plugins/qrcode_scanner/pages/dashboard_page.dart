import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/services/navigator_service.dart';
import 'package:mobile_app/services/network_service.dart';
import 'package:mobile_app/widgets/charts/chart_axis_scale.dart';
import 'package:mobile_app/widgets/swipeable_receipt_card.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

const Color _overviewBlue = Color(0xFF0866F5);
const Color _overviewSoftBlue = Color(0xFFEFF5FF);
const Color _overviewInk = Color(0xFF172B4D);
const Color _overviewMuted = Color(0xFF62748A);
const Color _overviewCanvas = Color(0xFFF7F9FC);
const Color _overviewBorder = Color(0xFFE8EDF2);

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onViewAllInvoices,
    this.onAddInvoice,
    this.onEditInvoice,
  });

  final VoidCallback? onViewAllInvoices;
  final VoidCallback? onAddInvoice;
  final ValueChanged<Receipt>? onEditInvoice;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const List<String> _currencies = ['KES', 'USD', 'EUR'];

  String _pendingCurrency = 'KES';
  String _appliedCurrency = 'KES';

  bool _isLoading = true;
  String? _errorMessage;
  bool _isEmployer = false;
  int _employeeCount = 0;
  List<Receipt> _allInvoices = const [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = context.read<AuthService>();
      final invoicesActions = context.read<InvoicesActions>();
      final employeesActions = context.read<EmployeesActions>();

      var role = await authService.getRole();
      if (role == null || role.isEmpty) {
        try {
          final profile = await authService.getProfile();
          role = profile['role']?.toString();
        } catch (_) {
          // Keep null role fallback if profile lookup is unavailable.
        }
      }
      final normalizedRole = role?.toLowerCase();
      final isEmployer =
          normalizedRole == 'employer' || normalizedRole == 'admin';

      if (!await NetworkService.isOnline()) {
        if (!mounted) return;
        setState(() {
          _isEmployer = isEmployer;
          _errorMessage = 'You appear to be offline. Connect and try again.';
          _isLoading = false;
        });
        return;
      }

      final invoicesFuture = invoicesActions.apiRepo.listAll();
      final employeesFuture = isEmployer
          ? _loadEmployeeCount(employeesActions)
          : Future<int?>.value(null);

      final invoices = await invoicesFuture;
      final employeeCount = await employeesFuture;

      if (!mounted) return;
      setState(() {
        _isEmployer = isEmployer;
        _allInvoices = invoices;
        if (employeeCount != null) {
          _employeeCount = employeeCount;
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load overview data: $error';
        _isLoading = false;
      });
    }
  }

  Future<int?> _loadEmployeeCount(EmployeesActions employeesActions) async {
    try {
      final list = await employeesActions.getEmployees();
      return list.length;
    } catch (_) {
      return null;
    }
  }

  void _applyCurrency() {
    setState(() {
      _appliedCurrency = _pendingCurrency;
    });
    _loadDashboardData();
  }

  void _navigateToRoute(String routeName, {Object? arguments}) {
    final tabNavigator = NavigatorService.tabNavigatorKey.currentState;
    if (tabNavigator != null) {
      tabNavigator.pushNamed(routeName, arguments: arguments);
      return;
    }
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  void _handleViewAllInvoices() {
    if (widget.onViewAllInvoices != null) {
      widget.onViewAllInvoices!();
      return;
    }
    _navigateToRoute('/invoices');
  }

  void _handleAddInvoice() {
    if (widget.onAddInvoice != null) {
      widget.onAddInvoice!();
      return;
    }
    _navigateToRoute('/form');
  }

  void _handleEditInvoice(Receipt receipt) {
    if (widget.onEditInvoice != null) {
      widget.onEditInvoice!(receipt);
      return;
    }
    final editRoute = _isEmployer
        ? '/dashboard/plugins/qrcode_scanner/invoice/employer'
        : '/dashboard/plugins/qrcode_scanner/invoice/employee';
    _navigateToRoute(editRoute, arguments: receipt.toJson());
  }

  String _normalizeCurrency(String raw) {
    final value = raw.trim().toLowerCase();
    if (value.isEmpty ||
        value.contains('kes') ||
        value.contains('ksh') ||
        value.contains('shilling')) {
      return 'KES';
    }
    if (value.contains('usd') ||
        value.contains('dollar') ||
        value.contains('\$')) {
      return 'USD';
    }
    if (value.contains('eur') || value.contains('euro') || value.contains('€')) {
      return 'EUR';
    }
    return raw.trim().toUpperCase();
  }

  String _currencyPrefix(String code) {
    switch (code) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'KES':
      default:
        return 'KSh ';
    }
  }

  String _formatMoney(double amount, String currencyCode) {
    final prefix = _currencyPrefix(currencyCode);
    final isWhole = (amount - amount.roundToDouble()).abs() < 0.005;
    final formatter = NumberFormat.decimalPattern('en_US');
    if (isWhole) {
      return '$prefix${formatter.format(amount.round())}';
    }
    final decimalFormatter = NumberFormat('#,##0.00', 'en_US');
    return '$prefix${decimalFormatter.format(amount)}';
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currencyInvoices = _allInvoices
        .where(
          (invoice) =>
              _normalizeCurrency(invoice.currency) == _appliedCurrency,
        )
        .toList();

    final todayInvoices = currencyInvoices
        .where((invoice) => _isSameDay(invoice.dateInvoice, today))
        .toList();

    final double expensesToday = todayInvoices.fold(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );
    final double totalExpenses = currencyInvoices.fold(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );

    final last7Days = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    final dailyExpenses = <double>[
      for (final day in last7Days)
        currencyInvoices
            .where((invoice) => _isSameDay(invoice.dateInvoice, day))
            .fold(0.0, (sum, item) => sum + item.totalAmount),
    ];

    final dailyVolumes = <double>[
      for (final day in last7Days)
        currencyInvoices
            .where((invoice) => _isSameDay(invoice.dateInvoice, day))
            .length
            .toDouble(),
    ];

    return Container(
      color: _overviewCanvas,
      child: RefreshIndicator(
        color: _overviewBlue,
        onRefresh: _loadDashboardData,
        child: _isLoading
            ? const _DashboardPageSkeleton()
            : LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final isWide = width >= 960;
                  final isTablet = width >= 640;
                  final horizontalPadding = isWide ? 24.0 : 16.0;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      20,
                      horizontalPadding,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(today, isTablet),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _ErrorBanner(
                            message: _errorMessage!,
                            onRetry: _loadDashboardData,
                          ),
                        ],
                        const SizedBox(height: 20),
                        _buildKpiSection(
                          width: width - (horizontalPadding * 2),
                          invoicesTodayCount: todayInvoices.length,
                          expensesToday: expensesToday,
                          totalInvoicesCount: currencyInvoices.length,
                          totalExpenses: totalExpenses,
                        ),
                        const SizedBox(height: 20),
                        _buildChartsSection(
                          isSideBySide: width >= 760,
                          days: last7Days,
                          dailyExpenses: dailyExpenses,
                          dailyVolumes: dailyVolumes,
                        ),
                        const SizedBox(height: 20),
                        _buildTodayInvoicesCard(
                          todayInvoices: todayInvoices,
                          expensesToday: expensesToday,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildHeader(DateTime today, bool isTablet) {
    final formattedDate = DateFormat('MMM d, yyyy').format(today);
    final subtitleText = _isEmployer
        ? 'Company invoice activity for $formattedDate.'
        : 'Your invoice activity for $formattedDate.';

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            color: _overviewInk,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitleText,
          style: const TextStyle(
            color: _overviewMuted,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD5DCE4)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _pendingCurrency,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: _overviewInk,
              ),
              style: const TextStyle(
                color: _overviewInk,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              dropdownColor: Colors.white,
              items: _currencies
                  .map(
                    (code) => DropdownMenuItem<String>(
                      value: code,
                      child: Text(code),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _pendingCurrency = value);
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: _applyCurrency,
            style: ElevatedButton.styleFrom(
              backgroundColor: _overviewBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Apply'),
          ),
        ),
      ],
    );

    if (isTablet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: titleBlock),
          const SizedBox(width: 16),
          controls,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleBlock,
        const SizedBox(height: 12),
        controls,
      ],
    );
  }

  Widget _buildKpiSection({
    required double width,
    required int invoicesTodayCount,
    required double expensesToday,
    required int totalInvoicesCount,
    required double totalExpenses,
  }) {
    const double spacing = 14;
    final int columns;
    if (width >= 900) {
      columns = 4;
    } else if (width >= 520) {
      columns = 2;
    } else {
      columns = 1;
    }

    final itemWidth = columns == 1
        ? width
        : (width - (spacing * (columns - 1))) / columns;

    final cards = <Widget>[
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Invoices today',
        value: invoicesTodayCount.toString(),
        subtitle: 'Submitted today',
        icon: Icons.receipt_long_outlined,
      ),
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Expenses today',
        value: _formatMoney(expensesToday, _appliedCurrency),
        subtitle: "Today's invoice total · $_appliedCurrency",
        icon: Icons.account_balance_wallet_outlined,
      ),
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Total invoices',
        value: totalInvoicesCount.toString(),
        subtitle: 'All invoices · $_appliedCurrency',
        icon: Icons.description_outlined,
      ),
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Total expenses',
        value: _formatMoney(totalExpenses, _appliedCurrency),
        subtitle: 'All-time invoice total · $_appliedCurrency',
        icon: Icons.calendar_today_outlined,
      ),
      if (_isEmployer)
        _OverviewKpiCard(
          width: itemWidth,
          title: 'Employees',
          value: _employeeCount.toString(),
          subtitle: 'Company employees',
          icon: Icons.groups_outlined,
        ),
    ];

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: cards,
    );
  }

  Widget _buildChartsSection({
    required bool isSideBySide,
    required List<DateTime> days,
    required List<double> dailyExpenses,
    required List<double> dailyVolumes,
  }) {
    final expensesCard = _Last7DaysChartCard(
      title: 'Expenses · last 7 days',
      days: days,
      values: dailyExpenses,
      defaultMaxY: 4,
      defaultInterval: 1,
      formatAxisValue: (value) =>
          '${_currencyPrefix(_appliedCurrency)}${_compactAxisNumber(value)}',
      formatTooltipValue: (value) => _formatMoney(value, _appliedCurrency),
    );

    final volumeCard = _Last7DaysChartCard(
      title: 'Invoice volume · last 7 days',
      days: days,
      values: dailyVolumes,
      defaultMaxY: 4,
      defaultInterval: 1,
      integerOnly: true,
      formatAxisValue: (value) => value.round().toString(),
      formatTooltipValue: (value) {
        final count = value.round();
        return '$count ${count == 1 ? 'invoice' : 'invoices'}';
      },
    );

    if (isSideBySide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: expensesCard),
          const SizedBox(width: 16),
          Expanded(child: volumeCard),
        ],
      );
    }

    return Column(
      children: [
        expensesCard,
        const SizedBox(height: 16),
        volumeCard,
      ],
    );
  }

  String _compactAxisNumber(double value) {
    final abs = value.abs();
    if (abs >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    if ((value - value.roundToDouble()).abs() < 0.005) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  Widget _buildTodayInvoicesCard({
    required List<Receipt> todayInvoices,
    required double expensesToday,
  }) {
    final count = todayInvoices.length;
    final countLabel = count == 1 ? '1 invoice' : '$count invoices';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _overviewBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Invoices today',
            style: TextStyle(
              color: _overviewInk,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$countLabel · ${_formatMoney(expensesToday, _appliedCurrency)}',
            style: const TextStyle(
              color: _overviewMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _handleViewAllInvoices,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'View all invoices',
                style: TextStyle(
                  color: _overviewBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (todayInvoices.isEmpty)
            _DashedEmptyBox(
              currencyCode: _appliedCurrency,
              onAddInvoice: _handleAddInvoice,
            )
          else
            Column(
              children: [
                for (var i = 0; i < todayInvoices.length; i++)
                  ReceiptListItem(
                    receipt: todayInvoices[i],
                    index: i,
                    showEmployee: _isEmployer,
                    onEdit: () => _handleEditInvoice(todayInvoices[i]),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _OverviewKpiCard extends StatelessWidget {
  const _OverviewKpiCard({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final double width;
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _overviewBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _overviewMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _overviewSoftBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: _overviewBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _overviewInk,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              color: _overviewMuted,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Last7DaysChartCard extends StatelessWidget {
  const _Last7DaysChartCard({
    required this.title,
    required this.days,
    required this.values,
    required this.defaultMaxY,
    required this.defaultInterval,
    required this.formatAxisValue,
    required this.formatTooltipValue,
    this.integerOnly = false,
  }) : assert(days.length == 7 && values.length == 7);

  final String title;
  final List<DateTime> days;
  final List<double> values;
  final double defaultMaxY;
  final double defaultInterval;
  final String Function(double) formatAxisValue;
  final String Function(double) formatTooltipValue;
  final bool integerOnly;

  @override
  Widget build(BuildContext context) {
    final peak = values.fold<double>(0.0, math.max);
    final double maxY;
    final double interval;

    if (peak <= 0) {
      maxY = defaultMaxY;
      interval = defaultInterval;
    } else if (integerOnly) {
      final scale = ChartAxisScale.forValues(values, divisions: 4);
      interval = math.max(1, scale.interval.ceilToDouble());
      maxY = math.max(defaultMaxY, (peak / interval).ceil() * interval);
    } else {
      final scale = ChartAxisScale.forValues(values, divisions: 4);
      maxY = scale.maxValue;
      interval = scale.interval;
    }

    final dateFmt = DateFormat('MMM d');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 22, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _overviewBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172B4D),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _overviewInk,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxY,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: Color(0xFFF0F3F7),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 54,
                      interval: interval,
                      getTitlesWidget: (value, meta) {
                        if (value > maxY + 0.001) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            formatAxisValue(value),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 11,
                              color: _overviewMuted,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= days.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            dateFmt.format(days[index]),
                            style: const TextStyle(
                              fontSize: 11,
                              color: _overviewMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => _overviewInk,
                    getTooltipItems: (spots) => spots.map((spot) {
                      final dayIndex = spot.spotIndex.clamp(0, days.length - 1);
                      return LineTooltipItem(
                        '${dateFmt.format(days[dayIndex])}\n${formatTooltipValue(spot.y)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < values.length; i++)
                        FlSpot(i.toDouble(), values[i]),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.25,
                    preventCurveOverShooting: true,
                    color: _overviewBlue,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: peak > 0,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 3.5,
                        color: _overviewBlue,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: peak > 0,
                      color: _overviewBlue.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedEmptyBox extends StatelessWidget {
  const _DashedEmptyBox({
    required this.currencyCode,
    required this.onAddInvoice,
  });

  final String currencyCode;
  final VoidCallback onAddInvoice;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(
        color: Color(0xFFD5DCE4),
        radius: 10,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 28,
              color: _overviewMuted,
            ),
            const SizedBox(height: 8),
            Text(
              'No invoices submitted today ($currencyCode).',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _overviewMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onAddInvoice,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add invoice'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _overviewBlue,
                side: const BorderSide(color: Color(0xFFD5DCE4)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final ui.PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3C6C0)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: Color(0xFFB03A2C),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF8A2B20),
                fontSize: 13,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _DashboardPageSkeleton extends StatelessWidget {
  const _DashboardPageSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5EAF0),
      highlightColor: const Color(0xFFF4F7FA),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 220,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 140,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width >= 760 ? 4 : 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.75,
            children: List.generate(
              4,
              (_) => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
