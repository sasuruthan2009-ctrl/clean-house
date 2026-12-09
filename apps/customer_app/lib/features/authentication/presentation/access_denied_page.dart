import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_provider.dart';

class AccessDeniedPage extends ConsumerWidget {
  const AccessDeniedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authSessionProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: Padding(
          padding: ChSpacing.pagePadding,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ChCard(
              elevated: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.gpp_bad_outlined, size: 44, color: scheme.error),
                  const SizedBox(height: ChSpacing.gutterLg),
                  Text(
                    'Access Denied',
                    style: ChTypography.headlineSmall(color: scheme.onSurface),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ChSpacing.gutterSm),
                  Text(
                    auth.errorMessage ??
                        'Your account role could not be verified.',
                    style: ChTypography.bodyMedium(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ChSpacing.gutterXl),
                  ChButton(
                    label: 'Retry Role Verification',
                    expanded: true,
                    onPressed: () =>
                        ref.read(authSessionProvider.notifier).restore(),
                  ),
                  const SizedBox(height: ChSpacing.gutterSm),
                  ChButton(
                    label: 'Sign Out',
                    variant: ChButtonVariant.outlined,
                    expanded: true,
                    onPressed: () =>
                        ref.read(authSessionProvider.notifier).signOut(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
