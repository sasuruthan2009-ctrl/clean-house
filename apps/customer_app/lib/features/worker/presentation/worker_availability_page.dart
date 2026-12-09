import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'worker_shell.dart';

class WorkerAvailabilityPage extends ConsumerWidget {
  const WorkerAvailabilityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerAvailability,
      title: 'Availability',
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          profileAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (worker) {
              final isAvailable = worker?.isAvailable ?? false;
              return ChCard(
                elevated: true,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Available for New Jobs',
                    style: ChTypography.titleSmall(color: scheme.onSurface),
                  ),
                  subtitle: Text(
                    worker == null
                        ? 'Connect Supabase to sync worker availability.'
                        : 'Area: ${worker.serviceArea}',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  value: isAvailable,
                  onChanged: (value) async {
                    try {
                      await ref
                          .read(workerRepositoryProvider)
                          .setAvailability(value);
                      ref.invalidate(workerProfileProvider);
                    } on AppFailure catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    }
                  },
                ),
              );
            },
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Assigned Schedule (Conflict Check)',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          assignmentsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(e.toString()),
            data: (jobs) => jobs.isEmpty
                ? ChCard(
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Text(
                      'No scheduled jobs.',
                      style: ChTypography.bodyMedium(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (final j in jobs) ...[
                        ChCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(j.bookingCode, style: ChTypography.titleSmall()),
                              Text(j.status.label),
                            ],
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterSm),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
