import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

class WorkerShell extends StatelessWidget {
  const WorkerShell({
    super.key,
    required this.currentRoute,
    this.title,
    required this.body,
    this.showAppBar = false,
  });

  final String currentRoute;
  final String? title;
  final Widget body;
  final bool showAppBar;

  static const _tabs = <(String route, IconData icon, IconData activeIcon, String label)>[
    (AppRoutes.workerHome, Icons.home_outlined, Icons.home, 'Home'),
    (AppRoutes.workerJobs, Icons.work_outline, Icons.work, 'Jobs'),
    (AppRoutes.workerSchedule, Icons.calendar_today_outlined, Icons.calendar_today, 'Schedule'),
    (AppRoutes.workerInbox, Icons.chat_bubble_outline, Icons.chat_bubble, 'Inbox'),
    (AppRoutes.workerProfile, Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selectedIndex = switch (currentRoute) {
      AppRoutes.workerJobs => 1,
      AppRoutes.workerSchedule => 2,
      AppRoutes.workerInbox => 3,
      AppRoutes.workerProfile => 4,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : ChColors.lightIvory,
      appBar: showAppBar && title != null ? AppBar(title: Text(title!)) : null,
      body: body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(
            top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ChSpacing.gutterSm,
              vertical: ChSpacing.gutterXs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _WorkerNavItem(
                      icon: i == selectedIndex ? _tabs[i].$3 : _tabs[i].$2,
                      label: _tabs[i].$4,
                      selected: i == selectedIndex,
                      onTap: () => context.go(_tabs[i].$1),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkerNavItem extends StatelessWidget {
  const _WorkerNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: ChRadius.fullAll,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: ChRadius.fullAll,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: ChTypography.labelSmall(color: fg).copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
