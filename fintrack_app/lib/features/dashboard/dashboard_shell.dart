import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../common/widgets/futuristic_bottom_nav.dart';
import '../common/widgets/futuristic_side_rail.dart';
import '../common/widgets/futuristic_top_bar.dart';
import '../reminders/reminders_screen.dart';
import '../reminders/widgets/add_reminder_sheet.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../transactions/screens/transactions_screen.dart';
import '../transactions/widgets/add_transaction_sheet.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _currentIndex = 0;

  static const List<_DashboardDestination> _destinations = [
    _DashboardDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      screen: TransactionsScreen(),
      action: DashboardAction.transaction,
    ),
    _DashboardDestination(
      label: 'Reminders',
      icon: Icons.alarm,
      screen: RemindersScreen(),
      action: DashboardAction.reminder,
    ),
    _DashboardDestination(
      label: 'Reports',
      icon: Icons.pie_chart_outline,
      screen: ReportsScreen(),
      action: DashboardAction.transaction,
    ),
    _DashboardDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      railIcon: Icons.settings,
      screen: SettingsScreen(),
      action: DashboardAction.none,
    ),
  ];

  void _handleNav(int index) {
    setState(() => _currentIndex = index);
  }

  void _onFabTap(BuildContext context) {
    final destination = _destinations[_currentIndex];
    switch (destination.action) {
      case DashboardAction.transaction:
        _showSheet(context, const AddTransactionSheet());
        break;
      case DashboardAction.reminder:
        _showSheet(context, const AddReminderSheet());
        break;
      case DashboardAction.none:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No quick action available on this tab.')),
        );
        break;
    }
  }

  void _showSheet(BuildContext context, Widget child) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1100;
    final navItems = _destinations
        .map((dest) => FuturisticNavItem(icon: dest.icon, label: dest.label))
        .toList();
    final sideItems = _destinations
        .map((dest) => FuturisticSideRailItem(dest.railIcon ?? dest.icon, dest.label))
        .toList();
    final currentScreen = _destinations[_currentIndex].screen;
    const bottomNavHeight = 86.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  FuturisticSideRail(
                    selectedIndex: _currentIndex,
                    items: sideItems,
                    onChanged: _handleNav,
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? AppSpacing.xl : AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FuturisticTopBar(
                          title: navItems[_currentIndex].label,
                          subtitle: 'Track Personal · Family · Shop finances',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            child: currentScreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 240 : AppSpacing.lg,
                  0,
                  isDesktop ? 240 : AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: SizedBox(
                  height: bottomNavHeight,
                  child: FuturisticBottomNav(
                    items: navItems,
                    currentIndex: _currentIndex,
                    onChanged: _handleNav,
                  ),
                ),
              ),
            ),
            Positioned(
              right: isDesktop ? AppSpacing.xl : AppSpacing.lg,
              bottom: AppSpacing.lg + bottomNavHeight + 12,
              child: _PrimaryFab(onTap: () => _onFabTap(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryFab extends StatelessWidget {
  const _PrimaryFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.accentDark,
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}

class _DashboardDestination {
  const _DashboardDestination({
    required this.label,
    required this.icon,
    this.railIcon,
    required this.screen,
    required this.action,
  });

  final String label;
  final IconData icon;
  final IconData? railIcon;
  final Widget screen;
  final DashboardAction action;
}

enum DashboardAction { transaction, reminder, none }
