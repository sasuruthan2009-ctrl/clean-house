import 'package:clean_house_core/clean_house_core.dart';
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
  String _category = 'All';

  static const _categories = <String>[
    'All',
    'Assignments',
    'Schedule',
    'Alerts',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    final sage = isDark ? ChColors.darkSage : ChColors.lightSage;
    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;
    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );

    return Scaffold(
      backgroundColor: isDark ? ChColors.darkBackground : ChColors.lightIvory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  borderRadius: ChRadius.fullAll,
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.workerHome);
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final jobs = assignmentsAsync.valueOrNull ?? const [];
                    setState(() {
                      _readIds.addAll(jobs.map((j) => j.id));
                    });
                  },
                  child: Text(
                    'Mark all as read',
                    style: ChTypography.labelMedium(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            Text(
              'Notifications',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Stay updated on your work.',
                    style: ChTypography.bodyMedium(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: ChSpacing.gutterSm),
                FilterChip(
                  label: const Text('Unread only'),
                  selected: _unreadOnly,
                  onSelected: (v) => setState(() => _unreadOnly = v),
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in _categories) ...[
                    ChoiceChip(
                      label: Text(cat),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                      showCheckmark: false,
                    ),
                    const SizedBox(width: ChSpacing.gutterSm),
                  ],
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            assignmentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Container(
                padding: const EdgeInsets.all(ChSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: ChRadius.lgAll,
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  'Unable to load notifications.',
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(ChSpacing.gutterLg),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: ChRadius.lgAll,
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No notifications',
                          style: ChTypography.titleSmall(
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

                final catFiltered = jobs.where((j) {
                  return switch (_category) {
                    'Assignments' => j.status == WorkerJobStatus.assigned,
                    'Schedule' => j.status != WorkerJobStatus.assigned,
                    'Alerts' => false,
                    _ => true,
                  };
                }).toList();

                final visible = _unreadOnly
                    ? catFiltered.where((j) => !_readIds.contains(j.id)).toList()
                    : catFiltered;

                if (visible.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(ChSpacing.gutterLg),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: ChRadius.lgAll,
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _unreadOnly
                              ? 'No unread notifications'
                              : 'No notifications in this category',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _unreadOnly
                              ? "You're caught up on all assignment, schedule, and operational updates."
                              : 'Switch back to All to see your other updates.',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterXs),
                        TextButton(
                          onPressed: () => setState(() {
                            _unreadOnly = false;
                            _category = 'All';
                          }),
                          child: const Text('Show all'),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    for (final job in visible) ...[
                      InkWell(
                        borderRadius: ChRadius.lgAll,
                        onTap: () {
                          setState(() => _readIds.add(job.id));
                          context.push(AppRoutes.workerJobPath(job.id));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(ChSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: ChRadius.lgAll,
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _readIds.contains(job.id)
                                      ? scheme.surfaceContainerLow
                                      : sageBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _readIds.contains(job.id)
                                      ? Icons.notifications_none
                                      : Icons.notifications_active_outlined,
                                  size: 18,
                                  color: _readIds.contains(job.id)
                                      ? scheme.onSurfaceVariant
                                      : sageFg,
                                ),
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
                                    const SizedBox(height: 2),
                                    Text(
                                      'Current status: ${job.status.label}',
                                      style: ChTypography.bodySmall(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!_readIds.contains(job.id))
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: sage,
                                    shape: BoxShape.circle,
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
