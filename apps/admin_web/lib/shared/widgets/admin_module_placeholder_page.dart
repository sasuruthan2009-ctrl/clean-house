import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';

class AdminModulePlaceholderPage extends StatelessWidget {
  const AdminModulePlaceholderPage({
    super.key,
    required this.title,
    required this.routePath,
    required this.summary,
    required this.icon,
  });

  final String title;
  final String routePath;
  final String summary;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ChSpacing.section),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ChCard(
            elevated: true,
            padding: const EdgeInsets.all(ChSpacing.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(ChSpacing.gutterMd),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: ChRadius.baseAll,
                      ),
                      child: Icon(icon, color: scheme.primary),
                    ),
                    const SizedBox(width: ChSpacing.gutterLg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: textTheme.headlineMedium),
                          const SizedBox(height: ChSpacing.gutterXs),
                          Text(
                            'Route: $routePath',
                            style: ChTypography.monoSmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ChSpacing.gutterLg),
                Text(summary, style: textTheme.bodyLarge),
                const SizedBox(height: ChSpacing.gutterLg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ChSpacing.gutterMd,
                    vertical: ChSpacing.gutterSm,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: ChRadius.smAll,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(
                    'Phase 1 Admin Module Placeholder — Supabase Auth & role-based '
                    'workflows will be connected in later phases.',
                    style: textTheme.labelMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
