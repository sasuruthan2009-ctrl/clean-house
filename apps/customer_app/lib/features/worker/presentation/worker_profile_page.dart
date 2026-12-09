import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../authentication/domain/auth_provider.dart';
import '../../settings/domain/theme_provider.dart';
import '../domain/worker_provider.dart';
import 'worker_shell.dart';

class WorkerProfilePage extends ConsumerWidget {
  const WorkerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authSessionProvider);
    final profileAsync = ref.watch(workerProfileProvider);
    final currentMode = ref.watch(themeModeProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerProfile,
      title: 'Worker Profile',
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          profileAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (worker) => ChCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker?.fullName ?? (auth.displayName ?? 'Worker Account'),
                    style: ChTypography.titleMedium(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    auth.email ?? 'Authenticated worker session',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Theme',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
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
    );
  }
}
