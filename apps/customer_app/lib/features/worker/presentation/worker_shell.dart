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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final index = switch (currentRoute) {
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go(AppRoutes.workerHome);
            case 1:
              context.go(AppRoutes.workerJobs);
            case 2:
              context.go(AppRoutes.workerSchedule);
            case 3:
              context.go(AppRoutes.workerInbox);
            case 4:
              context.go(AppRoutes.workerProfile);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Inbox',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
