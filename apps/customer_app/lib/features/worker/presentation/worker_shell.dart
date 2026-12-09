import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

class WorkerShell extends StatelessWidget {
  const WorkerShell({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.body,
  });

  final String currentRoute;
  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final index = switch (currentRoute) {
      AppRoutes.workerAvailability => 1,
      AppRoutes.workerInbox => 2,
      AppRoutes.workerProfile => 3,
      _ => 0,
    };

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: Text(title)),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go(AppRoutes.workerHome);
            case 1:
              context.go(AppRoutes.workerAvailability);
            case 2:
              context.go(AppRoutes.workerInbox);
            case 3:
              context.go(AppRoutes.workerProfile);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            selectedIcon: Icon(Icons.event_available),
            label: 'Availability',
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
