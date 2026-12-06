import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/human_resources/actions/employees_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/dashboard_charts_section.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/today_invoices_card.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/dashboard_page_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/services/navigator_service.dart';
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
  late final DashboardPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardPageViewModel(
      authService: context.read<AuthService>(),
      invoicesActions: context.read<InvoicesActions>(),
      employeesActions: context.read<EmployeesActions>(),
    );
    _viewModel.loadDashboardData();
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
    _navigateToRoute('/dashboard/plugins/qrcode-scanner/invoices');
  }

  void _handleAddInvoice() {
    if (widget.onAddInvoice != null) {
      widget.onAddInvoice!();
      return;
    }
    _navigateToRoute('/dashboard/plugins/qrcode-scanner/form');
  }

  void _handleEditInvoice(Receipt receipt) {
    if (widget.onEditInvoice != null) {
      widget.onEditInvoice!(receipt);
      return;
    }
    final editRoute = _viewModel.isEmployer
        ? '/dashboard/plugins/qrcode-scanner/invoice/employer'
        : '/dashboard/plugins/qrcode-scanner/invoice/employee';
    _navigateToRoute(editRoute, arguments: receipt.toJson());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) => _buildDashboard(),
    );
  }

  Widget _buildDashboard() {
    final overview = _viewModel.overviewFor(DateTime.now());
    return Container(
      color: _overviewCanvas,
      child: RefreshIndicator(
        color: _overviewBlue,
        onRefresh: _viewModel.loadDashboardData,
        child: _viewModel.isLoading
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
                        _buildHeader(overview.today, isTablet),
                        if (_viewModel.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _ErrorBanner(
                            message: _viewModel.errorMessage!,
                            onRetry: _viewModel.loadDashboardData,
                          ),
                        ],
                        const SizedBox(height: 20),
                        _buildKpiSection(
                          width: width - (horizontalPadding * 2),
                          invoicesTodayCount: overview.todayInvoices.length,
                          expensesToday: overview.expensesToday,
                          totalInvoicesCount: overview.currencyInvoices.length,
                          totalExpenses: overview.totalExpenses,
                        ),
                        const SizedBox(height: 20),
                        DashboardChartsSection(
                          isSideBySide: width >= 760,
                          days: overview.days,
                          dailyExpenses: overview.dailyExpenses,
                          dailyVolumes: overview.dailyVolumes,
                          formatExpenseAxisValue: (value) =>
                              '${_viewModel.currencyPrefix(_viewModel.appliedCurrency)}'
                              '${_viewModel.compactAxisNumber(value)}',
                          formatExpenseTooltipValue: (value) =>
                              _viewModel.formatMoney(
                                value,
                                _viewModel.appliedCurrency,
                              ),
                        ),
                        const SizedBox(height: 20),
                        TodayInvoicesCard(
                          todayInvoices: overview.todayInvoices,
                          expensesTodayLabel: _viewModel.formatMoney(
                            overview.expensesToday,
                            _viewModel.appliedCurrency,
                          ),
                          currencyCode: _viewModel.appliedCurrency,
                          showEmployee: _viewModel.isEmployer,
                          onViewAllInvoices: _handleViewAllInvoices,
                          onAddInvoice: _handleAddInvoice,
                          onEditInvoice: _handleEditInvoice,
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildHeader(DateTime today, bool isTablet) {
    final formattedDate = DateFormat('MMM d, yyyy').format(today);
    final subtitleText = _viewModel.isEmployer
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
              value: _viewModel.pendingCurrency,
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
              items: DashboardPageViewModel.currencies
                  .map(
                    (code) => DropdownMenuItem<String>(
                      value: code,
                      child: Text(code),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                _viewModel.setPendingCurrency(value);
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: _viewModel.applyCurrency,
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
      children: [titleBlock, const SizedBox(height: 12), controls],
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
        value: _viewModel.formatMoney(
          expensesToday,
          _viewModel.appliedCurrency,
        ),
        subtitle: "Today's invoice total · ${_viewModel.appliedCurrency}",
        icon: Icons.account_balance_wallet_outlined,
      ),
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Total invoices',
        value: totalInvoicesCount.toString(),
        subtitle: 'All invoices · ${_viewModel.appliedCurrency}',
        icon: Icons.description_outlined,
      ),
      _OverviewKpiCard(
        width: itemWidth,
        title: 'Total expenses',
        value: _viewModel.formatMoney(
          totalExpenses,
          _viewModel.appliedCurrency,
        ),
        subtitle: 'All-time invoice total · ${_viewModel.appliedCurrency}',
        icon: Icons.calendar_today_outlined,
      ),
      if (_viewModel.isEmployer)
        _OverviewKpiCard(
          width: itemWidth,
          title: 'Employees',
          value: _viewModel.employeeCount.toString(),
          subtitle: 'Company employees',
          icon: Icons.groups_outlined,
        ),
    ];

    return Wrap(spacing: spacing, runSpacing: spacing, children: cards);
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
                child: Icon(icon, size: 18, color: _overviewBlue),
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
              style: const TextStyle(color: Color(0xFF8A2B20), fontSize: 13),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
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
