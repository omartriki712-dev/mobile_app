import 'package:material_ui/material_ui.dart';

const _dashboardBlue = Color(0xFF0866F5);
const _dashboardInk = Color(0xFF172B4D);
const _dashboardMuted = Color(0xFF62748A);
const _dashboardCanvas = Color(0xFFF7F9FC);

class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.sidebarCollapsed,
    required this.showEmployerTools,
    required this.onNavigate,
    required this.onToggleSidebar,
    required this.content,
  });

  final String title;
  final String currentRoute;
  final bool sidebarCollapsed;
  final bool showEmployerTools;
  final ValueChanged<String> onNavigate;
  final VoidCallback onToggleSidebar;
  final Widget content;

  static const tabs = <DashboardDestination>[
    DashboardDestination('Overview', '/expenses', Icons.grid_view_rounded),
    DashboardDestination('Invoices', '/invoices', Icons.receipt_long_rounded),
    DashboardDestination('New invoice', '/form', Icons.add_box_rounded),
    DashboardDestination('Statistics', '/statistics', Icons.bar_chart_rounded),
    DashboardDestination('Profile', '/profile', Icons.person_outline_rounded),
  ];

  static const _drawerTabs = <DashboardDestination>[
    DashboardDestination('Invoices', '/invoices', Icons.receipt_long_rounded),
  ];

  static const _tools = <DashboardDestination>[
    DashboardDestination(
      'Suppliers',
      '/suppliers',
      Icons.local_shipping_outlined,
    ),
    DashboardDestination('Categories', '/categories', Icons.category_outlined),
    DashboardDestination('VAT report', '/vat', Icons.receipt_outlined),
    DashboardDestination('VAT rate', '/vat-rate', Icons.percent_rounded),
    DashboardDestination(
      'Leaderboard',
      '/leaderboard',
      Icons.leaderboard_outlined,
    ),
  ];

  static const _employerTools = <DashboardDestination>[
    DashboardDestination('Employees', '/employees', Icons.groups_outlined),
    DashboardDestination(
      'Departments',
      '/departments',
      Icons.apartment_outlined,
    ),
  ];

  static const titles = <String, String>{
    '/expenses': 'Overview',
    '/invoices': 'Invoices',
    '/form': 'New invoice',
    '/dashboard/plugins/qrcode_scanner/invoice/employee': 'New invoice',
    '/dashboard/plugins/qrcode_scanner/invoice/employer': 'New invoice',
    '/statistics': 'Statistics',
    '/employees': 'Employees',
    '/employees/create': 'Add employee',
    '/employees/edit': 'Edit employee',
    '/departments': 'Departments',
    '/departments/create': 'Add department',
    '/departments/edit': 'Edit department',
    '/profile': 'Profile',
    '/suppliers': 'Suppliers',
    '/categories': 'Categories',
    '/vat': 'VAT report',
    '/vat-rate': 'VAT rate analysis',
    '/leaderboard': 'Leaderboard',
    '/privacy-policy': 'Privacy Policy',
    '/maintenance': 'Maintenance',
  };

  static const _bottomNavItems = <DashboardBottomNavItem>[
    DashboardBottomNavItem(
      label: 'Dashboard',
      route: '/expenses',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    DashboardBottomNavItem(
      label: 'Add Invoice',
      route: '/form',
      icon: Icons.note_add_outlined,
      activeIcon: Icons.note_add_rounded,
    ),
    DashboardBottomNavItem(
      label: 'Statistics',
      route: '/statistics',
      icon: Icons.pie_chart_outline_rounded,
      activeIcon: Icons.pie_chart_rounded,
    ),
    DashboardBottomNavItem(
      label: 'Settings',
      route: '/profile',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        return Scaffold(
          backgroundColor: _dashboardCanvas,
          // Sidebar is a swipeable Drawer backed by DashboardSidebar.
          drawer: Drawer(
            width: 220,
            backgroundColor: _dashboardBlue,
            child: DashboardSidebar(
              currentRoute: currentRoute,
              collapsed: false,
              inDrawer: true,
              showEmployerTools: showEmployerTools,
              tabs: _drawerTabs,
              tools: _tools,
              employerTools: _employerTools,
              onNavigate: onNavigate,
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : DashboardBottomNavBar(
                  items: _bottomNavItems,
                  currentRoute: currentRoute,
                  onNavigate: onNavigate,
                ),
          body: Column(
            children: [
              const DashboardHeader(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: isWide ? 22 : 0,
                    bottom: isWide ? 18 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isWide) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: _dashboardInk,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      Expanded(
                        child: ColoredBox(color: Colors.white, child: content),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Top header bar extracted from DashboardScreen into dashboard_layout.dart.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.avatarLabel = 'M',
    this.onMenuPressed,
  });

  final String avatarLabel;
  final VoidCallback? onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      color: _dashboardBlue,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Builder(
            builder: (buttonContext) => IconButton(
              tooltip: 'Open menu',
              onPressed:
                  onMenuPressed ??
                  () => Scaffold.of(buttonContext).openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
            ),
          ),
          const Spacer(),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
            ),
            child: Text(
              avatarLabel,
              style: const TextStyle(
                color: _dashboardMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// Navigation sidebar extracted from DashboardScreen into dashboard_layout.dart.
class DashboardSidebar extends StatelessWidget {
  const DashboardSidebar({
    super.key,
    required this.currentRoute,
    required this.collapsed,
    required this.inDrawer,
    required this.showEmployerTools,
    required this.tabs,
    required this.tools,
    required this.employerTools,
    required this.onNavigate,
  });

  final String currentRoute;
  final bool collapsed;
  final bool inDrawer;
  final bool showEmployerTools;
  final List<DashboardDestination> tabs;
  final List<DashboardDestination> tools;
  final List<DashboardDestination> employerTools;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 18),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: Row(
              children: [
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 10),
                  const Text(
                    'QR Manager',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
                const Spacer(),
                if (inDrawer)
                  Builder(
                    builder: (ctx) => IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () => Scaffold.of(ctx).closeDrawer(),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 8),
          ...tabs.map((item) => _buildNavItem(item)),
          if (!collapsed)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 22, 12, 8),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: Color(0xFFC8DCFF),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ...tools.map((item) => _buildNavItem(item)),
          if (showEmployerTools)
            ...employerTools.map((item) => _buildNavItem(item)),
          _buildNavItem(
            const DashboardDestination(
              'Scan receipt',
              '/dashboard/scan',
              Icons.qr_code_scanner_rounded,
            ),
          ),
          _buildNavItem(
            const DashboardDestination(
              'Privacy Policy',
              '/privacy-policy',
              Icons.privacy_tip_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(DashboardDestination item) {
    final selected = currentRoute == item.route;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Tooltip(
        message: collapsed ? item.label : '',
        child: Builder(
          builder: (itemContext) => Material(
            color: selected
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: () {
                if (inDrawer) Scaffold.of(itemContext).closeDrawer();
                onNavigate(item.route);
              },
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 40,
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    Icon(item.icon, size: 19, color: Colors.white),
                    if (!collapsed) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom navigation bar shown on narrow / mobile screens.
class DashboardBottomNavBar extends StatelessWidget {
  const DashboardBottomNavBar({
    super.key,
    required this.items,
    required this.currentRoute,
    required this.onNavigate,
  });

  final List<DashboardBottomNavItem> items;
  final String currentRoute;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _dashboardBlue,
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: items.map((item) {
              final isActive = currentRoute == item.route;
              return Expanded(
                child: InkWell(
                  onTap: () => onNavigate(item.route),
                  splashColor: Colors.white.withValues(alpha: 0.15),
                  highlightColor: Colors.white.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white.withValues(alpha: 0.22)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w400,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class DashboardDestination {
  const DashboardDestination(this.label, this.route, this.icon);

  final String label;
  final String route;
  final IconData icon;
}

class DashboardBottomNavItem {
  const DashboardBottomNavItem({
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String route;
  final IconData icon;
  final IconData activeIcon;
}
