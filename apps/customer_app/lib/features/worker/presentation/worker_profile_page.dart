import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../authentication/domain/auth_provider.dart';
import '../../settings/domain/theme_provider.dart';
import '../domain/worker_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerProfilePage extends ConsumerWidget {
  const WorkerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final auth = ref.watch(authSessionProvider);
    final profileAsync = ref.watch(workerProfileProvider);
    final currentMode = ref.watch(themeModeProvider);

    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );
    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;

    return WorkerShell(
      currentRoute: AppRoutes.workerProfile,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            const WorkerDutyHeader(subtitleLabel: 'Worker Profile'),
            const SizedBox(height: ChSpacing.gutterMd),
            Text(
              'Profile',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'Account, availability & preferences.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            profileAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Container(
                padding: const EdgeInsets.all(ChSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: ChRadius.lgAll,
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  'Unable to load worker profile.',
                  style: ChTypography.bodySmall(color: scheme.error),
                ),
              ),
              data: (worker) {
                final name =
                    worker?.fullName ?? (auth.displayName ?? 'Worker Account');
                final area = (worker?.serviceArea ?? '').trim();
                final isAvailable = worker?.isAvailable ?? false;

                return Container(
                  padding: const EdgeInsets.all(ChSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: ChRadius.lgAll,
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundImage: AssetImage(
                          'assets/images/worker-home-2.jpg',
                        ),
                      ),
                      const SizedBox(width: ChSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: ChTypography.titleMedium(
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth.email ?? 'Authenticated worker session',
                              style: ChTypography.bodySmall(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            if (area.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Residential Specialist · $area',
                                style: ChTypography.labelSmall(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? sageBg
                              : scheme.surfaceContainerLow,
                          borderRadius: ChRadius.fullAll,
                        ),
                        child: Text(
                          isAvailable ? 'On Duty' : 'Off Duty',
                          style: ChTypography.labelSmall(
                            color: isAvailable
                                ? sageFg
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            Text(
              'Workspace',
              style: ChTypography.titleSmall(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: ChRadius.lgAll,
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.event_available_outlined,
                      color: scheme.onSurface,
                    ),
                    title: Text(
                      'Availability',
                      style: ChTypography.bodyMedium(color: scheme.onSurface),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: scheme.onSurfaceVariant,
                    ),
                    onTap: () => context.push(AppRoutes.workerAvailability),
                  ),
                  Divider(height: 1, color: borderColor),
                  ListTile(
                    leading: Icon(
                      Icons.notifications_none_rounded,
                      color: scheme.onSurface,
                    ),
                    title: Text(
                      'Notifications',
                      style: ChTypography.bodyMedium(color: scheme.onSurface),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: scheme.onSurfaceVariant,
                    ),
                    onTap: () => context.push(AppRoutes.workerNotifications),
                  ),
                  Divider(height: 1, color: borderColor),
                  ListTile(
                    leading: Icon(
                      Icons.support_agent_outlined,
                      color: scheme.onSurface,
                    ),
                    title: Text(
                      'Worker Support',
                      style: ChTypography.bodyMedium(color: scheme.onSurface),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: scheme.onSurfaceVariant,
                    ),
                    onTap: () => context.push(AppRoutes.workerSupport),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            Text(
              'Theme',
              style: ChTypography.titleSmall(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ],
              selected: {currentMode},
              onSelectionChanged: (sel) =>
                  ref.read(themeModeProvider.notifier).setThemeMode(sel.first),
            ),
            const SizedBox(height: ChSpacing.section),
            ChButton(
              label: 'Sign Out',
              variant: ChButtonVariant.outlined,
              icon: Icons.logout,
              expanded: true,
              onPressed: () async {
                await ref.read(authSessionProvider.notifier).signOut();
                if (context.mounted) context.go(AppRoutes.login);
              },
            ),
          ],
        ),
      ),
    );
  }
}
