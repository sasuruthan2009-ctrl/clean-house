import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../domain/worker_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerAvailabilityPage extends ConsumerStatefulWidget {
  const WorkerAvailabilityPage({super.key});

  @override
  ConsumerState<WorkerAvailabilityPage> createState() =>
      _WorkerAvailabilityPageState();
}

class _WorkerAvailabilityPageState
    extends ConsumerState<WorkerAvailabilityPage> {
  bool _saving = false;
  late DateTime _selectedDate;
  bool _markDayOff = false;
  final List<(TimeOfDay start, TimeOfDay end)> _slots = [
    (const TimeOfDay(hour: 9, minute: 0), const TimeOfDay(hour: 13, minute: 0)),
    (const TimeOfDay(hour: 14, minute: 0), const TimeOfDay(hour: 18, minute: 0)),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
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

  static String _dayTitle(DateTime d) {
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
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  static List<DateTime> _weekDays(DateTime anchor) {
    final monday = anchor.subtract(Duration(days: anchor.weekday - 1));
    return List<DateTime>.generate(7, (i) => monday.add(Duration(days: i)));
  }

  Future<void> _toggleAvailability(bool value) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(workerRepositoryProvider).setAvailability(value);
      ref.invalidate(workerProfileProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              value
                  ? 'You are now available for new assignment offers.'
                  : 'You are marked unavailable for new assignment offers.',
            ),
          ),
        );
      }
    } on AppFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    final sage = isDark ? ChColors.darkSage : ChColors.lightSage;
    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;

    final weekDays = _weekDays(_selectedDate);
    const weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;

    return WorkerShell(
      currentRoute: AppRoutes.workerAvailability,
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
              'Availability',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'Manage your availability for individual days.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            profileAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ChCard(
                child: Text(
                  'Unable to load availability status.',
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ),
              data: (worker) {
                final available = worker?.isAvailable ?? false;
                final approved = worker?.isApproved ?? false;
                return ChCard(
                  elevated: true,
                  child: Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor:
                          isDark ? ChColors.darkOnSage : ChColors.lightOnSage,
                      activeTrackColor: sage,
                      title: Text(
                        available ? 'Available' : 'Unavailable',
                        style: ChTypography.titleMedium(color: scheme.onSurface),
                      ),
                      subtitle: Text(
                        approved
                            ? 'You can receive new assignment offers for your available days.'
                            : 'Account approval pending by Clean House Admin.',
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      value: available,
                      onChanged:
                          (_saving || !approved) ? null : _toggleAvailability,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _monthYear(_selectedDate),
                  style: ChTypography.titleSmall(color: scheme.onSurface),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left, size: 20),
                      onPressed: () => setState(
                        () => _selectedDate =
                            _selectedDate.subtract(const Duration(days: 7)),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right, size: 20),
                      onPressed: () => setState(
                        () => _selectedDate =
                            _selectedDate.add(const Duration(days: 7)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.gutterSm,
                vertical: ChSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: ChRadius.mdAll,
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < weekDays.length; i++)
                    InkWell(
                      borderRadius: ChRadius.mdAll,
                      onTap: () => setState(() => _selectedDate = weekDays[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Column(
                          children: [
                            Text(
                              weekdayInitials[i],
                              style: ChTypography.labelSmall(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: weekDays[i].year == _selectedDate.year &&
                                        weekDays[i].month ==
                                            _selectedDate.month &&
                                        weekDays[i].day == _selectedDate.day
                                    ? scheme.primary
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${weekDays[i].day}',
                                style: ChTypography.titleSmall(
                                  color: weekDays[i].year ==
                                              _selectedDate.year &&
                                          weekDays[i].month ==
                                              _selectedDate.month &&
                                          weekDays[i].day == _selectedDate.day
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            ChCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isToday)
                            Text(
                              'TODAY',
                              style: ChTypography.labelSmall(color: sage),
                            ),
                          Text(
                            _dayTitle(_selectedDate),
                            style: ChTypography.titleMedium(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _markDayOff = !_markDayOff),
                        child: Text(_markDayOff ? 'Clear day off' : 'Mark day off'),
                      ),
                    ],
                  ),
                  const SizedBox(height: ChSpacing.gutterSm),
                  if (_markDayOff)
                    Container(
                      padding: const EdgeInsets.all(ChSpacing.gutterMd),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: ChRadius.mdAll,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Marked unavailable all day',
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          Text(
                            'You will not receive new offers for this date.',
                            style: ChTypography.bodySmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    for (var i = 0; i < _slots.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ChSpacing.gutterMd,
                          vertical: ChSpacing.gutterSm,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: ChRadius.mdAll,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_slots[i].$1.format(context)}  to  ${_slots[i].$2.format(context)}',
                              style: ChTypography.bodyMedium(
                                color: scheme.onSurface,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () =>
                                  setState(() => _slots.removeAt(i)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ChSpacing.gutterXs),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () async {
                          final start = await showTimePicker(
                            context: context,
                            initialTime: const TimeOfDay(hour: 9, minute: 0),
                          );
                          if (start == null || !context.mounted) return;
                          final end = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: (start.hour + 3) % 24,
                              minute: start.minute,
                            ),
                          );
                          if (end != null) {
                            setState(() => _slots.add((start, end)));
                          }
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add time period'),
                      ),
                    ),
                  ],
                  const SizedBox(height: ChSpacing.gutterMd),
                  ChButton(
                    label: 'Save Availability',
                    expanded: true,
                    isLoading: _saving,
                    onPressed: _saving
                        ? null
                        : () => _toggleAvailability(!_markDayOff),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            Text(
              'Existing Assignments',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            assignmentsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => ChCard(
                child: Text(
                  'Unable to check existing assignments.',
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ),
              data: (jobs) {
                final dayJobs = jobs.where((j) {
                  final d = j.scheduledAt.toLocal();
                  return d.year == _selectedDate.year &&
                      d.month == _selectedDate.month &&
                      d.day == _selectedDate.day &&
                      j.status != WorkerJobStatus.serviceCompleted;
                }).toList();

                if (dayJobs.isEmpty) {
                  return ChCard(
                    backgroundColor: sageBg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No assignment conflicts',
                          style: ChTypography.titleSmall(color: sageFg),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your availability for this date does not overlap any confirmed visits.',
                          style: ChTypography.bodySmall(color: sageFg),
                        ),
                      ],
                    ),
                  );
                }

                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${dayJobs.length} confirmed visit(s) on this date',
                        style: ChTypography.titleSmall(color: scheme.onSurface),
                      ),
                      const SizedBox(height: ChSpacing.gutterXs),
                      for (final j in dayJobs)
                        Text(
                          '• ${j.bookingCode} · ${j.serviceTitle} (${j.status.label})',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
