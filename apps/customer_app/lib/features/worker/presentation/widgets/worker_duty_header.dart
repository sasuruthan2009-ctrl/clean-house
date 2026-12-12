import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../domain/worker_provider.dart';

/// Shared Stitch Worker top bar: formatted date, On Duty / Off Duty sage pill,
/// notifications bell, and worker avatar.
class WorkerDutyHeader extends ConsumerWidget {
  const WorkerDutyHeader({
    super.key,
    this.subtitleLabel,
  });

  final String? subtitleLabel;

  static String _todayLabel() {
    final now = DateTime.now();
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
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final profileAsync = ref.watch(workerProfileProvider);
    final worker = profileAsync.valueOrNull;
    final onDuty = worker?.isAvailable ?? false;

    final sageBg = isDark
        ? ChColors.darkSageContainer
        : ChColors.lightSageContainer;
    final sageFg = isDark
        ? ChColors.darkOnSageContainer
        : ChColors.lightOnSageContainer;
    final sageDot = isDark ? ChColors.darkSage : ChColors.lightSage;

    return Row(
      children: [
        Expanded(
          child: Text(
            subtitleLabel ?? _todayLabel().toUpperCase(),
            style: ChTypography.labelSmall(
              color: scheme.onSurfaceVariant,
            ).copyWith(letterSpacing: 1.0),
          ),
        ),
        InkWell(
          borderRadius: ChRadius.fullAll,
          onTap: worker == null
              ? null
              : () async {
                  try {
                    await ref
                        .read(workerRepositoryProvider)
                        .setAvailability(!onDuty);
                    ref.invalidate(workerProfileProvider);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            e is AppFailure
                                ? e.message
                                : 'Unable to update duty status.',
                          ),
                        ),
                      );
                    }
                  }
                },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ChSpacing.gutterMd,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: onDuty ? sageBg : scheme.surfaceContainer,
              borderRadius: ChRadius.fullAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: onDuty ? sageDot : scheme.outline,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  profileAsync.isLoading && worker == null
                      ? 'Checking...'
                      : (onDuty ? 'On Duty' : 'Off Duty'),
                  style: ChTypography.labelSmall(
                    color: onDuty ? sageFg : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: ChSpacing.gutterSm),
        InkWell(
          borderRadius: ChRadius.fullAll,
          onTap: () => context.push(AppRoutes.workerNotifications),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.notifications_outlined,
              size: 18,
              color: scheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: ChSpacing.gutterSm),
        GestureDetector(
          onTap: () => context.go(AppRoutes.workerProfile),
          child: ClipOval(
            child: Image.asset(
              'assets/images/worker-home-1.jpg',
              width: 36,
              height: 36,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}
