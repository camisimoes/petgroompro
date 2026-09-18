import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class _TabSpec {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int branchIndex;
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.branchIndex,
  });
}

class AppNavigation extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  const AppNavigation({required this.navigationShell, super.key});

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation> {
  static const List<_TabSpec> _tabs = [
    _TabSpec(
      label: 'Agenda',
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.calendar_today,
      branchIndex: 0,
    ),
    _TabSpec(
      label: 'Calendário',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      branchIndex: 1,
    ),
    _TabSpec(
      label: 'Tutores',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      branchIndex: 2,
    ),
    _TabSpec(
      label: 'Pets',
      icon: Icons.pets_outlined,
      selectedIcon: Icons.pets,
      branchIndex: 3,
    ),
    _TabSpec(
      label: 'Serviços',
      icon: Icons.content_cut_outlined,
      selectedIcon: Icons.content_cut,
      branchIndex: 4,
    ),
    _TabSpec(
      label: 'Relatórios',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      branchIndex: 5,
    ),
  ];

  void _onTap(int visualIndex) {
    widget.navigationShell.goBranch(
      visualIndex,
      initialLocation: visualIndex == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentIndex = widget.navigationShell.currentIndex;

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: _onTap,
      backgroundColor: theme.colorScheme.surface,
      indicatorColor: AppTheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: theme.colorScheme.shadow,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: _tabs
          .map(
            (tab) => NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon, color: AppTheme.primary),
              label: tab.label,
            ),
          )
          .toList(),
    );
  }
}
