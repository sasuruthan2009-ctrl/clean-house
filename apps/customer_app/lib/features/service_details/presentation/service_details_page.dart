import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/data/catalog_data.dart';
import '../../availability/domain/availability_provider.dart';
import '../../cart/domain/cart_provider.dart';

class ServiceDetailsPage extends ConsumerStatefulWidget {
  const ServiceDetailsPage({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  @override
  ConsumerState<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends ConsumerState<ServiceDetailsPage> {
  String _selectedSize = '3 BHK';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final service = findCatalogService(widget.serviceId);
    final sizePrices = <String, int>{
      '1–2 BHK': ((service.priceInPaise * 0.76) / 100).round() * 100,
      '3 BHK': service.priceInPaise,
      '4+ BHK': ((service.priceInPaise * 1.32) / 100).round() * 100,
    };
    final activePrice = sizePrices[_selectedSize] ?? service.priceInPaise;
    final heroAsset = service.id == 'deep-cleaning'
        ? 'assets/images/service-detail-1.jpg'
        : service.imageAsset;

    return Scaffold(
      backgroundColor: scheme.surface,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ChSpacing.pageMargin,
            vertical: ChSpacing.gutterMd,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatInrFromPaise(activePrice),
                    style: ChTypography.headlineMedium(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: ChSpacing.gutterXl),
              Expanded(
                child: ChButton(
                  label: 'Add to Cart',
                  expanded: true,
                  onPressed: () {
                    ref.read(cartProvider.notifier).addOrIncrement(
                          service,
                          variantLabel: _selectedSize,
                          overridePriceInPaise: activePrice,
                        );
                    context.go(AppRoutes.cart);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: scheme.surface,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                heroAsset,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(ChSpacing.pageMargin),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  service.title,
                  style: ChTypography.headlineMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterXs),
                Text(
                  '${service.durationLabel} · ★ ${service.rating} '
                  '(${service.reviewCount} reviews) · ${service.teamLabel}',
                  style: ChTypography.bodyMedium(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                Text(
                  service.description,
                  style: ChTypography.bodyLarge(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.section),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Property Size',
                      style: ChTypography.titleMedium(color: scheme.onSurface),
                    ),
                    Text(
                      '$_selectedSize selected',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                Row(
                  children: sizePrices.entries.map((entry) {
                    final selected = entry.key == _selectedSize;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: entry.key == '4+ BHK' ? 0 : ChSpacing.gutterSm,
                        ),
                        child: InkWell(
                          borderRadius: ChRadius.baseAll,
                          onTap: () =>
                              setState(() => _selectedSize = entry.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: ChSpacing.gutterMd,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.primary
                                  : scheme.surfaceContainerLow,
                              borderRadius: ChRadius.baseAll,
                              border: Border.all(
                                color: selected
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  entry.key,
                                  style: ChTypography.labelMedium(
                                    color: selected
                                        ? scheme.onPrimary
                                        : scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyFormatter.formatInrFromPaise(
                                    entry.value,
                                  ),
                                  style: ChTypography.titleSmall(
                                    color: selected
                                        ? scheme.onPrimary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: ChSpacing.section),
                Text(
                  "What's Included",
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                const _IncludedTile(
                  icon: Icons.weekend_outlined,
                  title: 'Living & Rooms',
                  subtitle: 'Dusting, mopping & sofa vacuum',
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                const _IncludedTile(
                  icon: Icons.bathtub_outlined,
                  title: 'Bathrooms',
                  subtitle: 'Descaling & fixture sanitization',
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                const _IncludedTile(
                  icon: Icons.countertops_outlined,
                  title: 'Kitchen',
                  subtitle: 'Degreasing & counter polish',
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                const _IncludedTile(
                  icon: Icons.eco_outlined,
                  title: 'Eco Supplies',
                  subtitle: 'Non-toxic solutions included',
                ),
                const SizedBox(height: ChSpacing.section),
                ChCard(
                  child: Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/service-detail-2.jpg',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: ChSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verified ${service.teamLabel}',
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              'Background-checked · Equipment provided',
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
                const SizedBox(height: ChSpacing.section),
                _WorkerAvailabilityCard(
                  area: ref.watch(ephemeralVisitProvider).area,
                ),
                const SizedBox(height: ChSpacing.section),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncludedTile extends StatelessWidget {
  const _IncludedTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChCard(
      backgroundColor: scheme.surfaceContainerLow,
      padding: const EdgeInsets.all(ChSpacing.gutterMd),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.onSurface),
          const SizedBox(width: ChSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ChTypography.titleSmall(color: scheme.onSurface)),
                Text(
                  subtitle,
                  style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerAvailabilityCard extends ConsumerWidget {
  const _WorkerAvailabilityCard({required this.area});

  final String area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final workersAsync = ref.watch(availableWorkersProvider(area));

    return ChCard(
      backgroundColor: scheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Worker Availability ($area)',
            style: ChTypography.titleSmall(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          workersAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (err, _) => Text(
              err.toString(),
              style: ChTypography.bodySmall(color: scheme.error),
            ),
            data: (workers) {
              if (workers.isEmpty) {
                return Text(
                  'No verified workers currently listed for this area. '
                  'Availability is checked live from the backend.',
                  style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in workers)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '• ${w.fullName} · ${w.serviceArea}',
                        style: ChTypography.bodySmall(color: scheme.onSurface),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
