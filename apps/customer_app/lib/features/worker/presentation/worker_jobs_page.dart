import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerJobsPage extends ConsumerStatefulWidget {
  const WorkerJobsPage({super.key});

  @override
  ConsumerState<WorkerJobsPage> createState() => _WorkerJobsPageState();
}

class _WorkerJobsPageState extends ConsumerState<WorkerJobsPage> {
  String _statusFilter = 'All';
  String _dateFilter = 'All dates';

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day}/${local.month} · $hour:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;
    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );

    return WorkerShell(
      currentRoute: AppRoutes.workerJobs,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            const WorkerDutyHeader(),
            const SizedBox(height: ChSpacing.gutterMd),
            Text(
              'My Jobs',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'Manage your assigned visits.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            assignmentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: ChSpacing.section),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => ChCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Unable to load jobs right now.',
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
                final now = DateTime.now();
                final todayKey = '${now.year}-${now.month}-${now.day}';
                final tmrw = now.add(const Duration(days: 1));
                final tmrwKey = '${tmrw.year}-${tmrw.month}-${tmrw.day}';

                final upcomingCount = jobs
                    .where((j) => j.status == WorkerJobStatus.assigned)
                    .length;
                final activeCount = jobs
                    .where(
                      (j) =>
                          j.status != WorkerJobStatus.assigned &&
                          j.status != WorkerJobStatus.serviceCompleted,
                    )
                    .length;
                final doneCount = jobs
                    .where((j) => j.status == WorkerJobStatus.serviceCompleted)
                    .length;

                final filtered = jobs.where((j) {
                  final matchStatus = switch (_statusFilter) {
                    'Upcoming' => j.status == WorkerJobStatus.assigned,
                    'Active' => j.status != WorkerJobStatus.assigned &&
                        j.status != WorkerJobStatus.serviceCompleted,
                    'Done' => j.status == WorkerJobStatus.serviceCompleted,
                    _ => true,
                  };
                  if (!matchStatus) return false;
                  final d = j.scheduledAt.toLocal();
                  final key = '${d.year}-${d.month}-${d.day}';
                  return switch (_dateFilter) {
                    'Today' => key == todayKey,
                    'Tomorrow' => key == tmrwKey,
                    _ => true,
                  };
                }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tab in [
                            ('All', jobs.length),
                            ('Upcoming', upcomingCount),
                            ('Active', activeCount),
                            ('Done', doneCount),
                          ]) ...[
                            ChoiceChip(
                              label: Text('${tab.$1} (${tab.$2})'),
                              selected: _statusFilter == tab.$1,
                              onSelected: (_) =>
                                  setState(() => _statusFilter = tab.$1),
                              showCheckmark: false,
                            ),
                            const SizedBox(width: ChSpacing.gutterSm),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    Wrap(
                      spacing: ChSpacing.gutterSm,
                      children: [
                        for (final df in ['All dates', 'Today', 'Tomorrow'])
                          ChoiceChip(
                            label: Text(df),
                            selected: _dateFilter == df,
                            onSelected: (_) =>
                                setState(() => _dateFilter = df),
                            showCheckmark: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    if (filtered.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(ChSpacing.gutterLg),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: ChRadius.lgAll,
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'No assigned jobs',
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'New residential cleaning visits assigned to you will appear here.',
                              style: ChTypography.bodySmall(
                                color: scheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_statusFilter != 'All' ||
                                _dateFilter != 'All dates') ...[
                              const SizedBox(height: ChSpacing.gutterSm),
                              TextButton(
                                onPressed: () => setState(() {
                                  _statusFilter = 'All';
                                  _dateFilter = 'All dates';
                                }),
                                child: const Text('Reset filters'),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      for (final job in filtered) ...[
                        InkWell(
                          borderRadius: ChRadius.lgAll,
                          onTap: () => context.push(
                            AppRoutes.workerJobPath(job.id),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(ChSpacing.gutterMd),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: ChRadius.lgAll,
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: ChRadius.mdAll,
                                  child: Image.asset(
                                    'assets/images/worker-home-1.jpg',
                                    width: 56,
                                    height: 56,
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
                                        job.serviceTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: ChTypography.titleSmall(
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${job.bookingCode} · ${_formatTime(job.scheduledAt)}',
                                        style: ChTypography.bodySmall(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        job.status == WorkerJobStatus.assigned
                                            ? 'Address protected until accepted'
                                            : job.addressLabel,
                                        style: ChTypography.bodySmall(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: ChSpacing.gutterSm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: job.status ==
                                            WorkerJobStatus.assigned
                                        ? scheme.surfaceContainerLow
                                        : sageBg,
                                    borderRadius: ChRadius.fullAll,
                                  ),
                                  child: Text(
                                    job.status.label,
                                    style: ChTypography.labelSmall(
                                      color: job.status ==
                                              WorkerJobStatus.assigned
                                          ? scheme.onSurfaceVariant
                                          : sageFg,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
