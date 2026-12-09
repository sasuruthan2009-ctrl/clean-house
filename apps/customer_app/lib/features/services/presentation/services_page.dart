import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/data/catalog_data.dart';
import '../../authentication/domain/auth_provider.dart';
import '../../cart/domain/cart_provider.dart';

class ServicesPage extends ConsumerStatefulWidget {
  const ServicesPage({super.key});

  @override
  ConsumerState<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends ConsumerState<ServicesPage> {
  String _selectedFilter = 'All';

  static const _filters = <String>[
    'All',
    'Home Cleaning',
    'Deep Cleaning',
    'Kitchen & Bath',
    'Sofa & Upholstery',
    'Carpet & Rug',
    'Window Cleaning',
    'Pest Control',
  ];

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    final role = ref.read(authSessionProvider).role;
    context.go(
      role == AppRole.worker ? AppRoutes.workerHome : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cart = ref.watch(cartProvider);
    final cartIds = cart.map((e) => e.service.id).toSet();
    final canPop = context.canPop();

    final visibleServices = _selectedFilter == 'All'
        ? kCatalogServices
        : kCatalogServices
            .where((s) => s.categoryLabel == _selectedFilter)
            .toList();

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leadingWidth: 56 + ChSpacing.gutterSm,
          leading: Padding(
            padding: const EdgeInsets.only(
              left: ChSpacing.pageMargin,
              top: 6,
              bottom: 6,
            ),
            child: CircleAvatar(
              backgroundColor: scheme.surfaceContainerLow,
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                tooltip: 'Back',
                onPressed: () => _handleBack(context),
              ),
            ),
          ),
          title: const Text('Services'),
        ),
        body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ChSpacing.pageMargin,
                  ChSpacing.gutterLg,
                  ChSpacing.pageMargin,
                  ChSpacing.gutterMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Services',
                      style: ChTypography.headlineLarge(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      'Curated residential cleaning',
                      style: ChTypography.bodyMedium(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ChSpacing.pageMargin,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: ChSpacing.gutterSm),
                  itemBuilder: (context, index) {
                    final label = _filters[index];
                    final selected = label == _selectedFilter;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = label),
                      selectedColor: scheme.primary,
                      backgroundColor: scheme.surfaceContainerLow,
                      labelStyle: ChTypography.labelMedium(
                        color: selected
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                      side: BorderSide(
                        color: selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: ChRadius.fullAll,
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                ChSpacing.pageMargin,
                ChSpacing.gutterXl,
                ChSpacing.pageMargin,
                112,
              ),
              sliver: SliverList.separated(
                itemCount: visibleServices.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: ChSpacing.gutterMd),
                itemBuilder: (context, index) {
                  final service = visibleServices[index];
                  final isAdded = cartIds.contains(service.id);
                  return ChCard(
                    elevated: true,
                    padding: const EdgeInsets.all(ChSpacing.gutterMd),
                    onTap: () => context.push(
                      AppRoutes.serviceDetailsPath(service.id),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: ChRadius.mdAll,
                          child: Image.asset(
                            service.imageAsset,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: ChSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.title,
                                style: ChTypography.titleSmall(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${service.durationLabel} · ${service.description}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: ChTypography.bodySmall(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: ChSpacing.gutterSm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    CurrencyFormatter.formatInrFromPaise(
                                      service.priceInPaise,
                                    ),
                                    style: ChTypography.titleMedium(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  _AddToggleButton(
                                    isAdded: isAdded,
                                    onTap: () => ref
                                        .read(cartProvider.notifier)
                                        .toggleService(service),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _AddToggleButton extends StatelessWidget {
  const _AddToggleButton({
    required this.isAdded,
    required this.onTap,
  });

  final bool isAdded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: isAdded ? scheme.secondaryContainer : scheme.primary,
      borderRadius: ChRadius.fullAll,
      child: InkWell(
        borderRadius: ChRadius.fullAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ChSpacing.gutterMd,
            vertical: 6,
          ),
          child: Text(
            isAdded ? 'Added ✓' : 'Add',
            style: ChTypography.labelMedium(
              color:
                  isAdded ? scheme.onSecondaryContainer : scheme.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
