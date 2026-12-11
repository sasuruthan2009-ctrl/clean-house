import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerHomePage extends ConsumerWidget {
  const WorkerHomePage({super.key});

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerHome,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(workerProfileProvider);
            ref.invalidate(workerAssignmentsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              ChSpacing.pageMargin,
              ChSpacing.gutterMd,
              ChSpacing.pageMargin,
              ChSpacing.section,
            ),
            children: [
              const WorkerDutyHeader(subtitleLabel: 'Worker Home'),
              const SizedBox(height: ChSpacing.gutterMd),
              profileAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => ChCard(
                  child: Text(
                    'Unable to load worker profile right now.',
                    style: ChTypography.bodySmall(color: scheme.error),
                  ),
                ),
                data: (worker) {
                  final name = worker?.fullName ?? 'Specialist';
                  final area = (worker?.serviceArea ?? '').trim();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}, $name',
                        style: ChTypography.headlineMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        area.isNotEmpty
                            ? 'Residential Specialist · $area'
                            : 'Residential Specialist',
                        style: ChTypography.bodyMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: ChSpacing.section),
              assignmentsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: ChSpacing.section),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => ChCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Unable to load assignments.',
                          style: ChTypography.bodySmall(color: scheme.error),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(workerAssignmentsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (jobs) {
                  final activeJobs = jobs
                      .where((j) => j.status != WorkerJobStatus.serviceCompleted)
                      .toList();
                  final doneCount = jobs.length - activeJobs.length;
                  final currentVisit =
                      activeJobs.isNotEmpty ? activeJobs.first : null;
                  final upcoming = activeJobs.length > 1
                      ? activeJobs.sublist(1)
                      : const <WorkerAssignment>[];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${activeJobs.length}',
                            style: ChTypography.displayLarge(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: ChSpacing.gutterSm),
                          Text(
                            'visits remaining · $doneCount done',
                            style: ChTypography.bodyMedium(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: ChSpacing.gutterLg),
                      if (currentVisit == null)
                        ChCard(
                          backgroundColor: scheme.surfaceContainerLow,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your schedule is clear',
                                style: ChTypography.titleMedium(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: ChSpacing.gutterXs),
                              Text(
                                'New residential cleaning visits assigned to you will appear here as soon as they are confirmed.',
                                style: ChTypography.bodySmall(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        ChCard(
                          elevated: true,
                          onTap: () => context.push(
                            AppRoutes.workerJobPath(currentVisit.id),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Current Visit · ${currentVisit.bookingCode}',
                                    style: ChTypography.labelMedium(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? ChColors.darkSageContainer
                                          : ChColors.lightSageContainer,
                                      borderRadius: ChRadius.fullAll,
                                    ),
                                    child: Text(
                                      currentVisit.status.label,
                                      style: ChTypography.labelSmall(
                                        color: isDark
                                            ? ChColors.darkOnSageContainer
                                            : ChColors.lightOnSageContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: ChSpacing.gutterSm),
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: ChRadius.mdAll,
                                    child: Image.asset(
                                      'assets/images/worker-home-2.jpg',
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: ChSpacing.gutterMd),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          currentVisit.serviceTitle,
                                          style: ChTypography.titleMedium(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _formatTime(currentVisit.scheduledAt),
                                          style: ChTypography.bodySmall(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          currentVisit.status ==
                                                  WorkerJobStatus.assigned
                                              ? 'Address protected until accepted'
                                              : currentVisit.addressLabel,
                                          style: ChTypography.bodySmall(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: ChSpacing.gutterMd),
                              ChButton(
                                label: 'Open Visit Details',
                                expanded: true,
                                onPressed: () => context.push(
                                  AppRoutes.workerJobPath(currentVisit.id),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (upcoming.isNotEmpty) ...[
                        const SizedBox(height: ChSpacing.section),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Upcoming Schedule',
                              style: ChTypography.titleMedium(
                                color: scheme.onSurface,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go(AppRoutes.workerJobs),
                              child: const Text('View all'),
                            ),
                          ],
                        ),
                        const SizedBox(height: ChSpacing.gutterSm),
                        for (final job in upcoming.take(3)) ...[
                          ChCard(
                            onTap: () => context.push(
                              AppRoutes.workerJobPath(job.id),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        job.serviceTitle,
                                        style: ChTypography.titleSmall(
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        '${job.bookingCode} · ${_formatTime(job.scheduledAt)} · ${job.status.label}',
                                        style: ChTypography.bodySmall(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: ChSpacing.gutterSm),
                        ],
                      ],
                      const SizedBox(height: ChSpacing.section),
                      Text(
                        'Quick Actions',
                        style: ChTypography.titleMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: ChSpacing.gutterSm),
                      Wrap(
                        spacing: ChSpacing.gutterSm,
                        runSpacing: ChSpacing.gutterSm,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.work_outline, size: 16),
                            label: const Text('Jobs'),
                            onPressed: () => context.go(AppRoutes.workerJobs),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                            ),
                            label: const Text('Schedule'),
                            onPressed: () =>
                                context.go(AppRoutes.workerSchedule),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.event_available_outlined,
                              size: 16,
                            ),
                            label: const Text('Availability'),
                            onPressed: () =>
                                context.go(AppRoutes.workerAvailability),
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.support_agent_outlined,
                              size: 16,
                            ),
                            label: const Text('Support'),
                            onPressed: () =>
                                context.push(AppRoutes.workerSupport),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
