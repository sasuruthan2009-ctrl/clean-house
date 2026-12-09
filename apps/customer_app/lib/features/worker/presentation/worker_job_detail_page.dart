import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../location/presentation/ch_location_map_card.dart';
import '../domain/worker_provider.dart';

class WorkerJobDetailPage extends ConsumerWidget {
  const WorkerJobDetailPage({
    super.key,
    required this.assignmentId,
  });

  final String assignmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);
    final isSharing = ref.watch(workerLocationSharingProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Job Management')),
      body: assignmentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (jobs) {
          final job = jobs.where((j) => j.id == assignmentId).firstOrNull;
          if (job == null) {
            return Center(
              child: Text(
                'Assignment not found or unauthorized.',
                style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
              ),
            );
          }

          final nextStatus = job.status.nextStatus;
          return ListView(
            padding: ChSpacing.pagePadding,
            children: [
              ChLocationMapCard(
                locationLabel: job.addressLabel,
                statusLabel: job.status.label,
                latitude: job.latitude,
                longitude: job.longitude,
                showNavigationButton: true,
              ),
              const SizedBox(height: ChSpacing.gutterLg),
              ChCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Share Operational Location',
                    style: ChTypography.titleSmall(color: scheme.onSurface),
                  ),
                  subtitle: Text(
                    'Automatically stops when service is completed.',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  value: job.status == WorkerJobStatus.serviceCompleted
                      ? false
                      : isSharing,
                  onChanged: job.status == WorkerJobStatus.serviceCompleted
                      ? null
                      : (v) => ref
                          .read(workerLocationSharingProvider.notifier)
                          .setSharing(v),
                ),
              ),
              const SizedBox(height: ChSpacing.section),
              Text(
                'Job Lifecycle',
                style: ChTypography.titleMedium(color: scheme.onSurface),
              ),
              const SizedBox(height: ChSpacing.gutterMd),
              for (final step in WorkerJobStatus.values)
                ListTile(
                  dense: true,
                  leading: Icon(
                    step.index <= job.status.index
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: step.index <= job.status.index
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  title: Text(step.label),
                ),
              if (nextStatus != null) ...[
                const SizedBox(height: ChSpacing.gutterLg),
                ChButton(
                  label: 'Mark as ${nextStatus.label}',
                  expanded: true,
                  onPressed: () async {
                    try {
                      await ref.read(workerRepositoryProvider).advanceJobStatus(
                            assignment: job,
                            nextStatus: nextStatus,
                          );
                      if (nextStatus == WorkerJobStatus.serviceCompleted) {
                        ref
                            .read(workerLocationSharingProvider.notifier)
                            .setSharing(false);
                      }
                      ref.invalidate(workerAssignmentsProvider);
                    } on AppFailure catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
