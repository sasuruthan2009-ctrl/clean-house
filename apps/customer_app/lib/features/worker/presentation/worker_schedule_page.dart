import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerSchedulePage extends ConsumerStatefulWidget {
  const WorkerSchedulePage({super.key});

  @override
  ConsumerState<WorkerSchedulePage> createState() => _WorkerSchedulePageState();
}

class _WorkerSchedulePageState extends ConsumerState<WorkerSchedulePage> {
  bool _weekly = false;
  int _selectedDayOffset = 0;

  static String _dayLabel(DateTime d, int offset) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    if (offset == 0) return 'Today';
    return '${weekdays[d.weekday - 1]} ${d.day}';
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);
    final now = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).add(Duration(days: i)),
    );
    final selectedDate = days[_selectedDayOffset];

    return WorkerShell(
      currentRoute: AppRoutes.workerSchedule,
      body: SafeArea(
        child: ListView(
          padding: ChSpacing.pagePadding,
          children: [
            const WorkerDutyHeader(),
            const SizedBox(height: ChSpacing.gutterLg),
            Text(
              'My Schedule',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Plan your upcoming visits.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Daily'),
                  selected: !_weekly,
                  onSelected: (_) => setState(() => _weekly = false),
                  showCheckmark: false,
                ),
                const SizedBox(width: ChSpacing.gutterSm),
                ChoiceChip(
                  label: const Text('Weekly'),
                  selected: _weekly,
                  onSelected: (_) => setState(() => _weekly = true),
                  showCheckmark: false,
                ),
              ],
            ),
            if (!_weekly) ...[
              const SizedBox(height: ChSpacing.gutterMd),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < days.length; i++) ...[
                      ChoiceChip(
                        label: Text(_dayLabel(days[i], i)),
                        selected: _selectedDayOffset == i,
                        onSelected: (_) =>
                            setState(() => _selectedDayOffset = i),
                        showCheckmark: false,
                      ),
                      const SizedBox(width: ChSpacing.gutterSm),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: ChSpacing.gutterLg),
            assignmentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ChCard(
                child: Text(
                  'Unable to load schedule right now.',
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ),
              data: (jobs) {
                final filtered = jobs.where((j) {
                  final d = j.scheduledAt.toLocal();
                  if (_weekly) {
                    return !d.isBefore(days.first) &&
                        d.isBefore(days.last.add(const Duration(days: 1)));
                  }
                  return d.year == selectedDate.year &&
                      d.month == selectedDate.month &&
                      d.day == selectedDate.day;
                }).toList();

                if (filtered.isEmpty) {
                  return ChCard(
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No visits scheduled for this date',
                          style: ChTypography.titleMedium(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterXs),
                        Text(
                          'Your calendar is open on this day. Assigned visits will appear here automatically.',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${filtered.length} ${filtered.length == 1 ? 'visit' : 'visits'} scheduled',
                      style: ChTypography.labelLarge(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    for (final job in filtered) ...[
                      ChCard(
                        onTap: () =>
                            context.push(AppRoutes.workerJobPath(job.id)),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: ChRadius.mdAll,
                              child: Image.asset(
                                'assets/images/worker-home-1.jpg',
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: ChSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
