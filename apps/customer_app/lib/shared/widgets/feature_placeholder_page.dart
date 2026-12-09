import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';

/// Shared placeholder scaffold for unimplemented customer feature screens.
class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({
    super.key,
    required this.title,
    required this.routePath,
    required this.summary,
    this.icon = Icons.cleaning_services_outlined,
    this.showBackButton = true,
    this.extraContent,
  });

  final String title;
  final String routePath;
  final String summary;
  final IconData icon;
  final bool showBackButton;
  final Widget? extraContent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.go(AppRoutes.search),
          ),
          IconButton(
            tooltip: 'Cart',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => context.go(AppRoutes.cart),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: ChSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChCard(
                elevated: true,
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
                        const SizedBox(width: ChSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: textTheme.titleLarge),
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
                        'Phase 1 Architecture Placeholder — UI implementation scheduled for Phase 2.',
                        style: textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
              if (extraContent != null) ...[
                const SizedBox(height: ChSpacing.section),
                extraContent!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
