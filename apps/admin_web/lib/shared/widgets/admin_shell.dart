import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../features/authentication/domain/admin_auth_provider.dart';

class AdminNavItem {
  const AdminNavItem({
    required this.label,
    required this.route,
    required this.icon,
  });

  final String label;
  final String route;
  final IconData icon;
}

const adminNavItems = <AdminNavItem>[
  AdminNavItem(
    label: 'Dashboard',
    route: AdminRoutes.dashboard,
    icon: Icons.dashboard_outlined,
  ),
  AdminNavItem(
    label: 'Bookings',
    route: AdminRoutes.bookings,
    icon: Icons.event_note_outlined,
  ),
  AdminNavItem(
    label: 'Workers',
    route: AdminRoutes.workers,
    icon: Icons.badge_outlined,
  ),
  AdminNavItem(
    label: 'Availability',
    route: AdminRoutes.availability,
    icon: Icons.event_available_outlined,
  ),
  AdminNavItem(
    label: 'Services',
    route: AdminRoutes.services,
    icon: Icons.cleaning_services_outlined,
  ),
  AdminNavItem(
    label: 'Packages',
    route: AdminRoutes.packages,
    icon: Icons.inventory_2_outlined,
  ),
  AdminNavItem(
    label: 'Client Support',
    route: AdminRoutes.support,
    icon: Icons.support_agent_outlined,
  ),
  AdminNavItem(
    label: 'Inbox',
    route: AdminRoutes.inbox,
    icon: Icons.chat_bubble_outline,
  ),
  AdminNavItem(
    label: 'Policies',
    route: AdminRoutes.policies,
    icon: Icons.policy_outlined,
  ),
  AdminNavItem(
    label: 'Map Overview',
    route: AdminRoutes.mapOverview,
    icon: Icons.map_outlined,
  ),
  AdminNavItem(
    label: 'Payments',
    route: AdminRoutes.payments,
    icon: Icons.payments_outlined,
  ),
  AdminNavItem(
    label: 'Reports',
    route: AdminRoutes.reports,
    icon: Icons.bar_chart_outlined,
  ),
  AdminNavItem(
    label: 'Settings',
    route: AdminRoutes.settings,
    icon: Icons.settings_outlined,
  ),
];

/// Responsive operational shell with persistent desktop sidebar and compact
/// drawer navigation for smaller viewports.
class AdminShell extends ConsumerWidget {
  const AdminShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  static const double _desktopBreakpoint = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= _desktopBreakpoint;
    final currentTitle = adminNavItems
            .where((item) => currentLocation.startsWith(item.route))
            .firstOrNull
            ?.label ??
        'Operations';

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _AdminSidebar(currentLocation: currentLocation),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DesktopTopBar(title: currentTitle),
                  const Divider(height: 1),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTitle),
        actions: [
          IconButton(
            tooltip: 'Admin Sign In',
            icon: const Icon(Icons.login),
            onPressed: () => context.go(AdminRoutes.login),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: _AdminSidebar(
            currentLocation: currentLocation,
            onNavigate: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: child,
    );
  }
}

class _DesktopTopBar extends ConsumerWidget {
  const _DesktopTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final auth = ref.watch(adminAuthProvider);

    return Container(
      height: 64,
      color: scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: ChSpacing.section),
      child: Row(
        children: [
          Text(title, style: textTheme.titleLarge),
          const Spacer(),
          if (auth.isAuthorized)
            OutlinedButton.icon(
              onPressed: () => ref.read(adminAuthProvider.notifier).signOut(),
              icon: const Icon(Icons.logout, size: 16),
              label: Text(auth.email ?? 'Admin'),
            )
          else
            OutlinedButton.icon(
              onPressed: () => context.go(AdminRoutes.login),
              icon: const Icon(Icons.login, size: 16),
              label: const Text('Admin Sign In'),
            ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.currentLocation,
    this.onNavigate,
  });

  final String currentLocation;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 248,
      color: scheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ChSpacing.gutterXl,
              ChSpacing.section,
              ChSpacing.gutterXl,
              ChSpacing.gutterLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Clean House', style: textTheme.headlineSmall),
                const SizedBox(height: ChSpacing.gutterXs),
                Text(
                  'Operations Console',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(ChSpacing.gutterMd),
              children: [
                for (final item in adminNavItems) ...[
                  _SidebarTile(
                    item: item,
                    selected: currentLocation.startsWith(item.route),
                    onTap: () {
                      onNavigate?.call();
                      context.go(item.route);
                    },
                  ),
                  const SizedBox(height: ChSpacing.gutterXs),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AdminNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? scheme.primary : Colors.transparent,
      borderRadius: ChRadius.baseAll,
      child: InkWell(
        borderRadius: ChRadius.baseAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ChSpacing.gutterMd,
            vertical: ChSpacing.gutterMd,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: ChSpacing.gutterMd),
              Expanded(
                child: Text(
                  item.label,
                  style: textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
