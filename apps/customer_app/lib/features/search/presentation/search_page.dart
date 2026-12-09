import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/data/catalog_data.dart';
import '../../cart/domain/cart_provider.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  static const _quickChips = <String>[
    'Sofa Cleaning',
    'Kitchen Cleaning',
    'Pest Control',
    'Deep Cleaning',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visit = ref.watch(ephemeralVisitProvider);
    final cartIds =
        ref.watch(cartProvider).map((e) => e.service.id).toSet();

    final term = _query.trim().toLowerCase();
    final results = term.isEmpty
        ? kCatalogServices
        : kCatalogServices.where((s) {
            return s.title.toLowerCase().contains(term) ||
                s.categoryLabel.toLowerCase().contains(term) ||
                s.description.toLowerCase().contains(term);
          }).toList();

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Search & Location')),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          ChCard(
            backgroundColor: scheme.surfaceContainerLow,
            child: Row(
              children: [
                Icon(Icons.my_location, size: 20, color: scheme.primary),
                const SizedBox(width: ChSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${visit.area} (Current Area)',
                        style: ChTypography.titleSmall(color: scheme.onSurface),
                      ),
                      Text(
                        '${visit.cityLine} · Not saved',
                        style: ChTypography.bodySmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Guest',
                  style: ChTypography.labelMedium(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          ChTextField(
            controller: _controller,
            hintText: 'Search cleaning services...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          Text(
            'Recent Searches',
            style: ChTypography.labelLarge(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          Wrap(
            spacing: ChSpacing.gutterSm,
            runSpacing: ChSpacing.gutterSm,
            children: _quickChips.map((chip) {
              return ActionChip(
                label: Text(chip),
                onPressed: () {
                  _controller.text = chip;
                  setState(() => _query = chip);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Recommended Services (${results.length})',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          for (final service in results) ...[
            ChCard(
              padding: const EdgeInsets.all(ChSpacing.gutterMd),
              onTap: () =>
                  context.push(AppRoutes.serviceDetailsPath(service.id)),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: ChRadius.mdAll,
                    child: Image.asset(
                      service.imageAsset,
                      width: 64,
                      height: 64,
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
                        Text(
                          '${service.durationLabel} · ${CurrencyFormatter.formatInrFromPaise(service.priceInPaise)}',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref
                        .read(cartProvider.notifier)
                        .toggleService(service),
                    child: Text(
                      cartIds.contains(service.id) ? 'Added' : 'Add',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
          ],
        ],
      ),
    );
  }
}
