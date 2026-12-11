import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';

class WorkerNotificationsPage extends ConsumerStatefulWidget {
  const WorkerNotificationsPage({super.key});

  @override
  ConsumerState<WorkerNotificationsPage> createState() =>
      _WorkerNotificationsPageState();
}

class _WorkerNotificationsPageState
    extends ConsumerState<WorkerNotificationsPage> {
  final Set<String> _readIds = {};
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              final jobs = assignmentsAsync.valueOrNull ?? const [];
              setState(() {
                _readIds.addAll(jobs.map((j) => j.id));
              });
            },
            child: const Text('Mark all as read'),
          ),
        ],
      ),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          Text(
            'Stay updated on your work.',
            style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          Row(
            children: [
              FilterChip(
                label: const Text('Unread only'),
                selected: _unreadOnly,
                onSelected: (v) => setState(() => _unreadOnly = v),
              ),
            ],
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          assignmentsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ChCard(
              child: Text(
                'Unable to load notifications.',
                style: ChTypography.bodySmall(color: scheme.error),
              ),
            ),
            data: (jobs) {
              final visible = _unreadOnly
                  ? jobs.where((j) => !_readIds.contains(j.id)).toList()
                  : jobs;

              if (jobs.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No notifications',
                        style: ChTypography.titleMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Assignment updates, schedule changes, and operational announcements will appear here when issued.',
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (visible.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No unread notifications',
                        style: ChTypography.titleMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "You're caught up on all assignment, schedule, and operational updates.",
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _unreadOnly = false),
                        child: const Text('View all notifications'),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  for (final job in visible) ...[
                    ChCard(
                      onTap: () {
                        setState(() => _readIds.add(job.id));
                        context.push(AppRoutes.workerJobPath(job.id));
                      },
                      child: Row(
                        children: [
                          Icon(
                            _readIds.contains(job.id)
                                ? Icons.notifications_none
                                : Icons.notifications_active_outlined,
                            color: _readIds.contains(job.id)
                                ? scheme.onSurfaceVariant
                                : scheme.primary,
                          ),
                          const SizedBox(width: ChSpacing.gutterMd),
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
                                  'Current status: ${job.status.label}',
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
