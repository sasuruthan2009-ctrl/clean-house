import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../domain/admin_theme_provider.dart';

class SettingsPlaceholderPage extends ConsumerWidget {
  const SettingsPlaceholderPage({super.key});

  static const _options = <(ThemeMode mode, String label, IconData icon)>[
    (ThemeMode.light, 'Light', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
    (ThemeMode.system, 'System Default', Icons.settings_suggest_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final currentMode = ref.watch(adminThemeModeProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ChSpacing.section),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChCard(
                elevated: true,
                padding: const EdgeInsets.all(ChSpacing.section),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appearance',
                      style: ChTypography.headlineMedium(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      'Route: ${AdminRoutes.settings}',
                      style: ChTypography.monoSmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    Wrap(
                      spacing: ChSpacing.gutterMd,
                      runSpacing: ChSpacing.gutterMd,
                      children: _options.map((opt) {
                        final selected = currentMode == opt.$1;
                        return ChoiceChip(
                          avatar: Icon(
                            opt.$3,
                            size: 18,
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                          label: Text(opt.$2),
                          selected: selected,
                          onSelected: (_) => ref
                              .read(adminThemeModeProvider.notifier)
                              .setThemeMode(opt.$1),
                          selectedColor: scheme.primary,
                          labelStyle: ChTypography.labelLarge(
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterLg),
              ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Text(
                  'Platform configuration, service zones, and Supabase '
                  'role-based access settings will be connected in later phases.',
                  style: ChTypography.bodyMedium(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
