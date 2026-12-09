import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';
import '../../cart/domain/cart_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final visit = ref.watch(ephemeralVisitProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: scheme.surface,
      bottomNavigationBar: const ChFloatingBottomNav(
        currentRoute: AppRoutes.home,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroHeader(
              area: visit.area,
              cityLine: visit.cityLine,
              onLocationTap: () => context.push(AppRoutes.search),
              onSearchTap: () => context.push(AppRoutes.search),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(ChRadius.xl),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(
                  ChSpacing.pageMargin,
                  ChSpacing.gutterXl,
                  ChSpacing.pageMargin,
                  112,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Categories',
                      style: ChTypography.headlineSmall(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterXl),
                    _CategoryGrid(
                      onCategoryTap: () => context.go(AppRoutes.services),
                    ),
                    const SizedBox(height: ChSpacing.section),
                    _PromoBanner(
                      onTap: () => context.push(
                        AppRoutes.serviceDetailsPath('pest-control-pack'),
                      ),
                    ),
                    const SizedBox(height: ChSpacing.section),
                    Text(
                      'Popular Cleaning Services',
                      style: ChTypography.headlineSmall(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    Row(
                      children: [
                        Expanded(
                          child: _PopularServiceCard(
                            imageAsset: 'assets/images/home-3.jpg',
                            title: 'Deep Cleaning',
                            subtitle: 'From ₹1,899 · 4–5 hrs',
                            onTap: () => context.push(
                              AppRoutes.serviceDetailsPath('deep-cleaning'),
                            ),
                          ),
                        ),
                        const SizedBox(width: ChSpacing.gutterMd),
                        Expanded(
                          child: _PopularServiceCard(
                            imageAsset: 'assets/images/home-4.jpg',
                            title: 'Sofa & Upholstery',
                            subtitle: 'From ₹799 · 75 mins',
                            onTap: () => context.push(
                              AppRoutes.serviceDetailsPath('sofa-upholstery'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.area,
    required this.cityLine,
    required this.onLocationTap,
    required this.onSearchTap,
  });

  final String area;
  final String cityLine;
  final VoidCallback onLocationTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: 296 + topInset * 0.4,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home-1.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            color: ChColors.lightScrim.withValues(alpha: 0.40),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.pageMargin,
                vertical: ChSpacing.gutterMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: onLocationTap,
                        borderRadius: ChRadius.fullAll,
                        child: Row(
                          children: [
                            _CircleSurfaceButton(
                              icon: Icons.location_on_outlined,
                              onTap: onLocationTap,
                              surfaceColor: scheme.surface,
                              iconColor: scheme.onSurface,
                            ),
                            const SizedBox(width: ChSpacing.gutterMd),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  area,
                                  style: ChTypography.labelMedium(
                                    color: ChColors.lightOnPrimary,
                                  ).copyWith(letterSpacing: 0.6),
                                ),
                                Text(
                                  cityLine,
                                  style: ChTypography.bodySmall(
                                    color: ChColors.lightOnPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _CircleSurfaceButton(
                        icon: Icons.search,
                        onTap: onSearchTap,
                        surfaceColor: scheme.surface,
                        iconColor: scheme.onSurface,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'Home Care, Made\nEffortless.',
                    style: ChTypography.displayLargeMobile(
                      color: ChColors.lightOnPrimary,
                    ),
                  ),
                  const SizedBox(height: 44),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleSurfaceButton extends StatelessWidget {
  const _CircleSurfaceButton({
    required this.icon,
    required this.onTap,
    required this.surfaceColor,
    required this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color surfaceColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surfaceColor,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: ChShadows.elevated,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.onCategoryTap});

  final VoidCallback onCategoryTap;

  static const _items = <(String label, IconData icon)>[
    ('Home\nCleaning', Icons.home_outlined),
    ('Deep\nCleaning', Icons.auto_awesome_outlined),
    ('Kitchen\nCleaning', Icons.countertops_outlined),
    ('Bathroom\nCleaning', Icons.cleaning_services_outlined),
    ('Sofa &\nUpholstery', Icons.weekend_outlined),
    ('Carpet &\nRug', Icons.layers_outlined),
    ('Window\nCleaning', Icons.window_outlined),
    ('Pest\nControl', Icons.verified_user_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: ChSpacing.gutterLg,
        crossAxisSpacing: ChSpacing.gutterSm,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final item = _items[index];
        return InkWell(
          onTap: onCategoryTap,
          borderRadius: ChRadius.baseAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(item.$2, size: 24, color: scheme.onSurface),
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              Text(
                item.$1,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: ChTypography.labelMedium(color: scheme.onSurface),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: ChRadius.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 144,
          decoration: const BoxDecoration(
            boxShadow: ChShadows.card,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/home-2.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
              Container(
                color: ChColors.lightScrim.withValues(alpha: 0.55),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ChSpacing.gutterXl,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.75,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Make your home\npest-free',
                          style: ChTypography.headlineSmall(
                            color: ChColors.lightOnPrimary,
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterXs),
                        Text(
                          '2-visit eco pest-control pack',
                          style: ChTypography.bodySmall(
                            color: ChColors.lightOnPrimary,
                          ),
                        ),
                      ],
                    ),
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

class _PopularServiceCard extends StatelessWidget {
  const _PopularServiceCard({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: ChRadius.lgAll,
        boxShadow: ChShadows.subtle,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: ChRadius.lgAll,
        child: InkWell(
          borderRadius: ChRadius.lgAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(ChSpacing.gutterSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: ChRadius.mdAll,
                  child: Image.asset(
                    imageAsset,
                    height: 96,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ChSpacing.gutterXs,
                    ChSpacing.gutterSm,
                    ChSpacing.gutterXs,
                    ChSpacing.gutterXs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ChTypography.titleSmall(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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
