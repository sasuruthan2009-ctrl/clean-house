import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../location/presentation/ch_location_map_card.dart';
import '../domain/worker_provider.dart';

class WorkerJobDetailPage extends ConsumerStatefulWidget {
  const WorkerJobDetailPage({
    super.key,
    required this.assignmentId,
  });

  final String assignmentId;

  @override
  ConsumerState<WorkerJobDetailPage> createState() =>
      _WorkerJobDetailPageState();
}

class _WorkerJobDetailPageState extends ConsumerState<WorkerJobDetailPage> {
  bool _updating = false;

  static int _stageNumber(WorkerJobStatus status) {
    switch (status) {
      case WorkerJobStatus.assigned:
        return 1;
      case WorkerJobStatus.accepted:
        return 2;
      case WorkerJobStatus.onTheWay:
        return 3;
      case WorkerJobStatus.arrived:
        return 4;
      case WorkerJobStatus.serviceStarted:
        return 5;
      case WorkerJobStatus.serviceCompleted:
        return 6;
    }
  }

  Future<void> _advance(
    WorkerAssignment job,
    WorkerJobStatus nextStatus,
  ) async {
    if (_updating) return;
    setState(() => _updating = true);
    try {
      await ref.read(workerRepositoryProvider).advanceJobStatus(
            assignment: job,
            nextStatus: nextStatus,
          );
      ref.invalidate(workerAssignmentsProvider);
    } on AppFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: assignmentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            'Unable to load job details.',
            style: ChTypography.bodyMedium(color: scheme.error),
          ),
        ),
        data: (jobs) {
          final match = jobs.cast<WorkerAssignment?>().firstWhere(
                (j) => j?.id == widget.assignmentId,
                orElse: () => null,
              );
          if (match == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Job Details')),
              body: const Center(child: Text('Assignment not found.')),
            );
          }

          final nextStatus = match.status.nextStatus;
          final stage = _stageNumber(match.status);
          final canSeeAddress = match.status != WorkerJobStatus.assigned;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: scheme.surface,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.asset(
                    'assets/images/worker-job-details-1.jpg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SliverPadding(
                padding: ChSpacing.pagePadding,
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          match.bookingCode,
                          style: ChTypography.labelLarge(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Chip(label: Text(match.status.label)),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      match.serviceTitle,
                      style: ChTypography.headlineMedium(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    Text(
                      'Job Progress · Stage $stage of 6',
                      style: ChTypography.titleSmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    if (!canSeeAddress)
                      ChCard(
                        backgroundColor: scheme.surfaceContainerLow,
                        child: Row(
                          children: [
                            Icon(Icons.lock_outline, color: scheme.primary),
                            const SizedBox(width: ChSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Address protected until accepted',
                                    style: ChTypography.titleSmall(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Customer location is visible only after you accept this assignment.',
                                    style: ChTypography.bodySmall(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ChLocationMapCard(
                        locationLabel: match.addressLabel,
                        statusLabel: match.status.label,
                        latitude: match.latitude,
                        longitude: match.longitude,
                        showNavigationButton: true,
                      ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    ChCard(
                      backgroundColor: scheme.surfaceContainerLow,
                      onTap: () => context.push(AppRoutes.workerSupport),
                      child: Row(
                        children: [
                          Icon(
                            Icons.support_agent_outlined,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: ChSpacing.gutterMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Need help on this visit?',
                                  style: ChTypography.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Reach dispatch or operations support',
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text('Contact Support'),
                        ],
                      ),
                    ),
                    const SizedBox(height: ChSpacing.section),
                    if (nextStatus != null)
                      ChButton(
                        label: nextStatus == WorkerJobStatus.accepted
                            ? 'Accept Assignment'
                            : 'Mark ${nextStatus.label}',
                        expanded: true,
                        isLoading: _updating,
                        onPressed:
                            _updating ? null : () => _advance(match, nextStatus),
                      )
                    else
                      ChCard(
                        backgroundColor: scheme.surfaceContainerLow,
                        child: Text(
                          'Service completed and recorded in status history.',
                          style: ChTypography.bodyMedium(
                            color: scheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
