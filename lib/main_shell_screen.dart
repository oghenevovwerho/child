import 'package:child/app_router.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShellScreen extends StatelessWidget {
  final Widget child;

  const MainShellScreen({super.key, required this.child});

  int _locationIndex(String loc) {
    if (loc.startsWith(AppRoutes.subjects)) return 1;
    if (loc.startsWith(AppRoutes.assignments)) return 2;
    if (loc.startsWith(AppRoutes.grades)) return 3;
    if (loc.startsWith(AppRoutes.schedule)) return 4;
    if (loc.startsWith(AppRoutes.payments)) return 5;
    if (loc.startsWith(AppRoutes.settings)) return 6;
    return 0;
  }

  void _onTap(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.dashboard);
      case 1:
        context.go(AppRoutes.subjects);
      case 2:
        context.go(AppRoutes.assignments);
      case 3:
        context.go(AppRoutes.grades);
      case 4:
        context.go(AppRoutes.schedule);
      case 5:
        context.go(AppRoutes.payments);
      case 6:
        context.go(AppRoutes.settings);
      // case 6:
      //   context.go(AppRoutes.payment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final current = _locationIndex(location);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                _NavItem(
                  icon: AppIcons.gridView,
                  activeIcon: AppIcons.gridViewFilled,
                  label: 'Home',
                  isActive: current == 0,
                  onTap: () => _onTap(context, 0),
                ),
                _NavItem(
                  icon: AppIcons.subjectsOut,
                  activeIcon: AppIcons.subjects,
                  label: 'Subjects',
                  isActive: current == 1,
                  onTap: () => _onTap(context, 1),
                ),
                _NavItem(
                  icon: AppIcons.assignmentsOut,
                  activeIcon: AppIcons.assignments,
                  label: 'Tasks',
                  isActive: current == 2,
                  onTap: () => _onTap(context, 2),
                ),
                _NavItem(
                  icon: AppIcons.gradesOut,
                  activeIcon: AppIcons.grades,
                  label: 'Grades',
                  isActive: current == 3,
                  onTap: () => _onTap(context, 3),
                ),
                _NavItem(
                  icon: AppIcons.scheduleOut,
                  activeIcon: AppIcons.schedule,
                  label: 'Schedule',
                  isActive: current == 4,
                  onTap: () => _onTap(context, 4),
                ),
                _NavItem(
                  icon: AppIcons.payments,
                  activeIcon: AppIcons.paymentFilled,
                  label: 'Payments',
                  isActive: current == 5,
                  onTap: () => _onTap(context, 5),
                ),
                _NavItem(
                  icon: FluentIcons.apps_settings_20_regular,
                  activeIcon: FluentIcons.apps_settings_20_filled,
                  label: 'Settings',
                  isActive: current == 6,
                  onTap: () => _onTap(context, 6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 750),
                child: Icon(
                  isActive ? activeIcon : icon,
                  key: ValueKey(isActive),
                  size: 22,
                  color: isActive
                      ? AppColors.primary
                      : (isDark ? Colors.white70 : Colors.black.withAlpha(190)),
                ),
              ),
              SizedBox(height: 1),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isActive
                      ? AppColors.primary
                      : (isDark ? Colors.white70 : Colors.black.withAlpha(190)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
