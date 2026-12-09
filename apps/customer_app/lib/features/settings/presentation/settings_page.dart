import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';
import '../domain/theme_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _bookingNotifications = true;
  bool _ephemeralLocationOnly = true;

  static const _options = <(ThemeMode mode, String title, String subtitle, IconData icon)>[
    (
      ThemeMode.light,
      'Light',
      'Always use the light theme',
      Icons.light_mode_outlined,
    ),
    (
      ThemeMode.dark,
      'Dark',
      'Always use the dark theme',
      Icons.dark_mode_outlined,
    ),
    (
      ThemeMode.system,
      'System Default',
      'Follow operating system preference',
      Icons.settings_suggest_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentMode = ref.watch(themeModeProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: scheme.surface,
      bottomNavigationBar: const ChFloatingBottomNav(
        currentRoute: AppRoutes.settings,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterLg,
            ChSpacing.pageMargin,
            116,
          ),
          children: [
            Text(
              'Settings',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Appearance, privacy, notifications, and account access',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            ChCard(
              onTap: () => context.push(AppRoutes.profile),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: const Icon(Icons.person_outline, size: 20),
                  ),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile & Session',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'Manage guest/client session & bookings',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            Text(
              'Theme',
              style: ChTypography.headlineSmall(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            for (final option in _options) ...[
              ChCard(
                elevated: currentMode == option.$1,
                backgroundColor: currentMode == option.$1
                    ? scheme.surface
                    : scheme.surfaceContainerLow,
                onTap: () => ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(option.$1),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: ChRadius.baseAll,
                      ),
                      alignment: Alignment.center,
                      child: Icon(option.$4, size: 20, color: scheme.onSurface),
                    ),
                    const SizedBox(width: ChSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.$2,
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          Text(
                            option.$3,
                            style: ChTypography.bodySmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      currentMode == option.$1
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: currentMode == option.$1
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterSm),
            ],
            const SizedBox(height: ChSpacing.section),
            Text(
              'Privacy & Notifications',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            ChCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                  SwitchListTile(
                    title: Text(
                      'Ephemeral location only',
                      style: ChTypography.titleSmall(color: scheme.onSurface),
                    ),
                    subtitle: Text(
                      'Never save home addresses or background location',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    value: _ephemeralLocationOnly,
                    onChanged: (v) =>
                        setState(() => _ephemeralLocationOnly = v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(
                      'Booking status updates',
                      style: ChTypography.titleSmall(color: scheme.onSurface),
                    ),
                    subtitle: Text(
                      'Notify when a worker is assigned or arrives',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    value: _bookingNotifications,
                    onChanged: (v) =>
                        setState(() => _bookingNotifications = v),
                  ),
                ],
                ),
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            ChCard(
              onTap: () => context.push(AppRoutes.policy),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Policies & Terms',
                    style: ChTypography.titleSmall(color: scheme.onSurface),
                  ),
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            ChCard(
              backgroundColor: scheme.surfaceContainerLow,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'App Version',
                    style: ChTypography.bodyMedium(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '1.0.0',
                    style: ChTypography.monoSmall(color: scheme.onSurface),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
