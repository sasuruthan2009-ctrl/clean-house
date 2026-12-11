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
  DateTime _selectedDate = DateTime.now();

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
    final scheme = Theme.of(context).colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final assignmentsAsync = ref.watch(workerAssignmentsProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerAvailability,
      body: SafeArea(
        child: ListView(
          padding: ChSpacing.pagePadding,
          children: [
            const WorkerDutyHeader(),
            const SizedBox(height: ChSpacing.gutterLg),
            Text(
              'Availability',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Manage your availability for new assignment offers.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            profileAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ChCard(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          available ? 'Available' : 'Unavailable',
                          style: ChTypography.titleMedium(
                            color: scheme.onSurface,
                          ),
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
                        onChanged: (_saving || !approved)
                            ? null
                            : _toggleAvailability,
                      ),
                    ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            ChCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected Date',
                        style: ChTypography.labelMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: ChTypography.titleMedium(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 60)),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: const Text('Change Date'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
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
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No assignment conflicts',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your availability for this date does not overlap any confirmed visits.',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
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
