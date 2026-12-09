import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/admin_login_page.dart';
import '../features/bookings/presentation/bookings_placeholder_page.dart';
import '../features/cleaning_teams/presentation/admin_workers_page.dart';
import '../features/dashboard/presentation/dashboard_placeholder_page.dart';
import '../features/packages/presentation/packages_placeholder_page.dart';
import '../features/payments/presentation/payments_placeholder_page.dart';
import '../features/reports/presentation/reports_placeholder_page.dart';
import '../features/services/presentation/services_placeholder_page.dart';
import '../features/settings/presentation/settings_placeholder_page.dart';
import '../shared/widgets/admin_module_placeholder_page.dart';
import '../shared/widgets/admin_route_error_page.dart';
import '../shared/widgets/admin_shell.dart';
import 'routes.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AdminRoutes.dashboard,
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        name: 'login',
        builder: (context, state) => const AdminLoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AdminShell(
            currentLocation: state.uri.path,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AdminRoutes.dashboard,
            name: 'dashboard',
            builder: (context, state) => const DashboardPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.bookings,
            name: 'bookings',
            builder: (context, state) => const BookingsPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.workers,
            name: 'workers',
            builder: (context, state) => const AdminWorkersPage(),
          ),
          GoRoute(
            path: AdminRoutes.availability,
            name: 'availability',
            builder: (context, state) => const AdminModulePlaceholderPage(
              title: 'Worker Availability',
              routePath: AdminRoutes.availability,
              icon: Icons.event_available_outlined,
              summary: 'Monitor live approved worker availability by service area.',
            ),
          ),
          GoRoute(
            path: AdminRoutes.services,
            name: 'services',
            builder: (context, state) => const ServicesPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.packages,
            name: 'packages',
            builder: (context, state) => const PackagesPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.support,
            name: 'support',
            builder: (context, state) => const AdminModulePlaceholderPage(
              title: 'Client Support',
              routePath: AdminRoutes.support,
              icon: Icons.support_agent_outlined,
              summary: 'Resolve escalated customer support tickets.',
            ),
          ),
          GoRoute(
            path: AdminRoutes.inbox,
            name: 'inbox',
            builder: (context, state) => const AdminModulePlaceholderPage(
              title: 'Inbox & Communication',
              routePath: AdminRoutes.inbox,
              icon: Icons.chat_bubble_outline,
              summary: 'Operational messaging with workers and clients.',
            ),
          ),
          GoRoute(
            path: AdminRoutes.policies,
            name: 'policies',
            builder: (context, state) => const AdminModulePlaceholderPage(
              title: 'Policy Management',
              routePath: AdminRoutes.policies,
              icon: Icons.policy_outlined,
              summary: 'Manage approved booking, cancellation, payment, and privacy policies.',
            ),
          ),
          GoRoute(
            path: AdminRoutes.mapOverview,
            name: 'mapOverview',
            builder: (context, state) => const AdminModulePlaceholderPage(
              title: 'Map & Location Overview',
              routePath: AdminRoutes.mapOverview,
              icon: Icons.map_outlined,
              summary: 'Operational service area and active visit locations.',
            ),
          ),
          GoRoute(
            path: AdminRoutes.payments,
            name: 'payments',
            builder: (context, state) => const PaymentsPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.reports,
            name: 'reports',
            builder: (context, state) => const ReportsPlaceholderPage(),
          ),
          GoRoute(
            path: AdminRoutes.settings,
            name: 'settings',
            builder: (context, state) => const SettingsPlaceholderPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => AdminRouteErrorPage(
      location: state.uri.toString(),
      error: state.error?.toString(),
    ),
  );
});
