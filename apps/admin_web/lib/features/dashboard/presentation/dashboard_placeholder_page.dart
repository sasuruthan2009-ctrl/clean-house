import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../operations/domain/admin_providers.dart';

class DashboardPlaceholderPage extends ConsumerWidget {
  const DashboardPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final statsAsync = ref.watch(adminDashboardStatsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ChSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Operational Overview',
            style: ChTypography.headlineMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          Text(
            'Route: ${AdminRoutes.dashboard}',
            style: ChTypography.monoSmall(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterXl),
          statsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (stats) {
              final cards = <(String label, int value)>[
                ('Total Bookings', stats.totalBookings),
                ('Pending Bookings', stats.pendingBookings),
                ('Active Jobs', stats.activeJobs),
                ('Completed Jobs', stats.completedJobs),
                ('Available Workers', stats.availableWorkers),
                ('Open Support Issues', stats.openSupportIssues),
              ];
              return Wrap(
                spacing: ChSpacing.gutterLg,
                runSpacing: ChSpacing.gutterLg,
                children: cards.map((c) {
                  return SizedBox(
                    width: 210,
                    child: ChCard(
                      elevated: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.$1,
                            style: ChTypography.labelMedium(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: ChSpacing.gutterSm),
                          Text(
                            '${c.$2}',
                            style: ChTypography.headlineLarge(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
