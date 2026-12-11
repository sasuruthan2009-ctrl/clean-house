import 'package:clean_house_core/clean_house_core.dart';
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
  late DateTime _anchorDate;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _anchorDate = DateTime(now.year, now.month, now.day);
    _selectedDate = _anchorDate;
  }

  static String _monthYear(DateTime d) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[d.month - 1]} ${d.year}';
  }

  static String _dayHeader(DateTime d) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final isToday =
        d.year == now.year && d.month == now.month && d.day == now.day;
    final base = '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
    return isToday ? '$base · Today' : base;
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }

  static List<DateTime> _weekDays(DateTime anchor) {
    final monday = anchor.subtract(Duration(days: anchor.weekday - 1));
    return List<DateTime>.generate(7, (i) => monday.add(Duration(days: i)));
  }

  void _shiftSelectedDate(int days) {
    final next = _selectedDate.add(Duration(days: days));
    setState(() {
      _selectedDate = next;
      _anchorDate = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);
    final weekDays = _weekDays(_anchorDate);
    const weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final sage = isDark ? ChColors.darkSage : ChColors.lightSage;
    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;

    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );

    return WorkerShell(
      currentRoute: AppRoutes.workerSchedule,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            WorkerDutyHeader(subtitleLabel: _monthYear(_selectedDate)),
            const SizedBox(height: ChSpacing.gutterMd),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Schedule',
                        style: ChTypography.headlineMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Plan your upcoming visits.',
                        style: ChTypography.bodyMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: ChRadius.fullAll,
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                        icon: Icon(
                          Icons.chevron_left,
                          size: 18,
                          color: scheme.onSurface,
                        ),
                        onPressed: () => _shiftSelectedDate(-1),
                      ),
                      InkWell(
                        borderRadius: ChRadius.fullAll,
                        onTap: () {
                          final now = DateTime.now();
                          final today = DateTime(now.year, now.month, now.day);
                          setState(() {
                            _anchorDate = today;
                            _selectedDate = today;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Text(
                            'Today',
                            style: ChTypography.labelMedium(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                        icon: Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: scheme.onSurface,
                        ),
                        onPressed: () => _shiftSelectedDate(1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            assignmentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: ChSpacing.section),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Container(
                padding: const EdgeInsets.all(ChSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: ChRadius.mdAll,
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Unable to load schedule right now.',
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
                final dayJobs = jobs.where((j) {
                  final d = j.scheduledAt.toLocal();
                  return d.year == _selectedDate.year &&
                      d.month == _selectedDate.month &&
                      d.day == _selectedDate.day;
                }).toList()
                  ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ChSpacing.gutterXs,
                        vertical: ChSpacing.gutterSm,
                      ),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: ChRadius.mdAll,
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          for (var i = 0; i < weekDays.length; i++)
                            _WeekDayCell(
                              weekday: weekdayInitials[i],
                              dayNumber: weekDays[i].day,
                              selected: weekDays[i].year == _selectedDate.year &&
                                  weekDays[i].month == _selectedDate.month &&
                                  weekDays[i].day == _selectedDate.day,
                              hasVisits: jobs.any((j) {
                                final d = j.scheduledAt.toLocal();
                                return d.year == weekDays[i].year &&
                                    d.month == weekDays[i].month &&
                                    d.day == weekDays[i].day;
                              }),
                              sageColor: sage,
                              onTap: () =>
                                  setState(() => _selectedDate = weekDays[i]),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _dayHeader(_selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: ChSpacing.gutterSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: dayJobs.isEmpty
                                ? scheme.surfaceContainerLow
                                : sageBg,
                            borderRadius: ChRadius.fullAll,
                          ),
                          child: Text(
                            '${dayJobs.length} ${dayJobs.length == 1 ? 'visit' : 'visits'}',
                            style: ChTypography.labelSmall(
                              color: dayJobs.isEmpty
                                  ? scheme.onSurfaceVariant
                                  : sageFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    if (dayJobs.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ChSpacing.gutterLg,
                          vertical: ChSpacing.gutterLg,
                        ),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: ChRadius.mdAll,
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerLow,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.event_available_outlined,
                                size: 18,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: ChSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'No visits scheduled for this date',
                                    style: ChTypography.titleSmall(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Your calendar is open. Assigned visits will appear here automatically.',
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
                      for (var i = 0; i < dayJobs.length; i++)
                        _TimelineVisitRow(
                          job: dayJobs[i],
                          timeLabel: _formatTime(dayJobs[i].scheduledAt),
                          isFirst: i == 0,
                          isLast: i == dayJobs.length - 1,
                          cardBg: cardBg,
                          borderColor: borderColor,
                          sageColor: sage,
                          sageBg: sageBg,
                          sageFg: sageFg,
                          onTap: () => context.push(
                            AppRoutes.workerJobPath(dayJobs[i].id),
                          ),
                        ),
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

class _TimelineVisitRow extends StatelessWidget {
  const _TimelineVisitRow({
    required this.job,
    required this.timeLabel,
    required this.isFirst,
    required this.isLast,
    required this.cardBg,
    required this.borderColor,
    required this.sageColor,
    required this.sageBg,
    required this.sageFg,
    required this.onTap,
  });

  final WorkerAssignment job;
  final String timeLabel;
  final bool isFirst;
  final bool isLast;
  final Color cardBg;
  final Color borderColor;
  final Color sageColor;
  final Color sageBg;
  final Color sageFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isActive = job.status != WorkerJobStatus.assigned &&
        job.status != WorkerJobStatus.serviceCompleted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  timeLabel,
                  style: ChTypography.labelMedium(color: scheme.onSurface),
                ),
                Text(
                  job.bookingCode,
                  style: ChTypography.labelSmall(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 14,
                  color: isFirst ? Colors.transparent : borderColor,
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isActive ? sageColor : scheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : borderColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: ChSpacing.gutterMd),
              child: InkWell(
                onTap: onTap,
                borderRadius: ChRadius.mdAll,
                child: Container(
                  padding: const EdgeInsets.all(ChSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: ChRadius.mdAll,
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              job.serviceTitle,
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? sageBg
                                  : scheme.surfaceContainerLow,
                              borderRadius: ChRadius.fullAll,
                            ),
                            child: Text(
                              job.status.label,
                              style: ChTypography.labelSmall(
                                color: isActive
                                    ? sageFg
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            job.status == WorkerJobStatus.assigned
                                ? Icons.lock_outline
                                : Icons.location_on_outlined,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              job.status == WorkerJobStatus.assigned
                                  ? 'Address protected until accepted'
                                  : job.addressLabel,
                              style: ChTypography.bodySmall(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.weekday,
    required this.dayNumber,
    required this.selected,
    required this.hasVisits,
    required this.sageColor,
    required this.onTap,
  });

  final String weekday;
  final int dayNumber;
  final bool selected;
  final bool hasVisits;
  final Color sageColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: ChRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weekday,
              style: ChTypography.labelSmall(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? scheme.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$dayNumber',
                style: ChTypography.titleSmall(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: hasVisits ? sageColor : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
