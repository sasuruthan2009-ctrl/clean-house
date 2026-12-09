import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'worker_shell.dart';

class WorkerHomePage extends ConsumerWidget {
  const WorkerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerHome,
      title: 'Worker Home',
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          profileAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (worker) => ChCard(
              elevated: true,
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: const Icon(Icons.cleaning_services_outlined),
                  ),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          worker?.fullName ?? 'Verified Worker',
                          style: ChTypography.titleMedium(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          worker == null
                              ? 'Availability: Backend sync pending'
                              : (worker.isAvailable
                                  ? 'Available for assignments'
                                  : 'Unavailable'),
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Assigned Jobs',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          assignmentsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (jobs) {
              if (jobs.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Text(
                    'No active or upcoming assignments found.',
                    style: ChTypography.bodyMedium(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              final activeCount = jobs
                  .where((j) => j.status != WorkerJobStatus.serviceCompleted)
                  .length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChCard(
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Text(
                      "Today's Summary: $activeCount active · ${jobs.length} total",
                      style: ChTypography.labelLarge(color: scheme.onSurface),
                    ),
                  ),
                  const SizedBox(height: ChSpacing.gutterMd),
                  for (final job in jobs) ...[
                    ChCard(
                      onTap: () => context.push(
                        AppRoutes.workerJobPath(job.id),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${job.bookingCode} · ${job.serviceTitle}',
                                  style: ChTypography.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  job.addressLabel,
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(label: Text(job.status.label)),
                        ],
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
