import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/statistics_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/category_stats.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/global_stats.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/pages/supplier_stats.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/view_models/statistics_screen_viewmodel.dart';
import 'package:provider/provider.dart';

const Color _blue = Color(0xFF0866F5);

Widget _buildYearOverview(int year, ValueChanged<int?> onYearChanged, List<int> availableYears, bool isLoadingYears) => GlobalStats(
      selectedYear: year,
      onYearChanged: onYearChanged,
      availableYears: availableYears,
      isLoadingYears: isLoadingYears,
    );
Widget _buildSuppliers(int year, ValueChanged<int?> onYearChanged, List<int> availableYears, bool isLoadingYears) => SupplierStats(
      selectedYear: year,
      onYearChanged: onYearChanged,
      availableYears: availableYears,
      isLoadingYears: isLoadingYears,
    );
Widget _buildCategories(int year, ValueChanged<int?> onYearChanged, List<int> availableYears, bool isLoadingYears) => CategoryStats(
      selectedYear: year,
      onYearChanged: onYearChanged,
      availableYears: availableYears,
      isLoadingYears: isLoadingYears,
    );

class StatisticsTab {
  const StatisticsTab({
    required this.title,
    required this.icon,
    required this.pageBuilder,
  });

  final String title;
  final IconData icon;
  final Widget Function(int year, ValueChanged<int?> onYearChanged, List<int> availableYears, bool isLoadingYears) pageBuilder;
}

const List<StatisticsTab> statisticsTabs = [
  StatisticsTab(
    title: 'Year overview',
    icon: Icons.show_chart_rounded,
    pageBuilder: _buildYearOverview,
  ),
  StatisticsTab(
    title: 'Suppliers',
    icon: Icons.local_shipping_outlined,
    pageBuilder: _buildSuppliers,
  ),
  StatisticsTab(
    title: 'Categories',
    icon: Icons.category_outlined,
    pageBuilder: _buildCategories,
  ),
];

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final StatisticsScreenViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: statisticsTabs.length, vsync: this);
    _viewModel = StatisticsScreenViewModel(
      statisticsActions: context.read<StatisticsActions>(),
    )..loadAvailableYears();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) => DefaultTabController(
        length: statisticsTabs.length,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              _StatisticsTabBar(controller: _tabController),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    for (final tab in statisticsTabs)
                      tab.pageBuilder(
                        _viewModel.selectedYear,
                        _viewModel.selectYear,
                        _viewModel.availableYears,
                        _viewModel.isLoadingYears,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatisticsTabBar extends StatelessWidget {
  const _StatisticsTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _blue,
      child: TabBar(
        controller: controller,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
        tabs: [
          for (final tab in statisticsTabs)
            Tab(
              height: 46,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(tab.icon, size: 16),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      tab.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
