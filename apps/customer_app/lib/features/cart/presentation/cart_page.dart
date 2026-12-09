import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';
import '../domain/cart_provider.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  static const _dates = <String>[
    'Today, Dec 9',
    'Thu, Dec 10',
    'Fri, Dec 11',
  ];

  static const _times = <String>[
    '09:00 AM',
    '11:30 AM',
    '03:00 PM',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(cartProvider);
    final visit = ref.watch(ephemeralVisitProvider);

    final subtotal = items.fold<int>(0, (sum, i) => sum + i.lineTotalInPaise);
    final discount = items.length >= 2 ? 25000 : 0;
    final total = (subtotal - discount).clamp(0, 99999999);

    return Scaffold(
      extendBody: true,
      backgroundColor: scheme.surface,
      bottomNavigationBar: const ChFloatingBottomNav(
        currentRoute: AppRoutes.cart,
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
              'Cart & Booking',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              '${items.length} services · Ready to schedule',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            if (items.isEmpty)
              ChCard(
                child: Column(
                  children: [
                    Text(
                      'Your cart is empty',
                      style: ChTypography.titleMedium(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterSm),
                    ChButton(
                      label: 'Browse Services',
                      onPressed: () => context.go(AppRoutes.services),
                    ),
                  ],
                ),
              )
            else ...[
              for (final item in items) ...[
                ChCard(
                  padding: const EdgeInsets.all(ChSpacing.gutterMd),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: ChRadius.mdAll,
                        child: Image.asset(
                          item.service.imageAsset,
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
                              item.service.title,
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              '${item.service.durationLabel}'
                              '${item.variantLabel != null ? ' · ${item.variantLabel}' : ''}',
                              style: ChTypography.bodySmall(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: ChSpacing.gutterXs),
                            Text(
                              CurrencyFormatter.formatInrFromPaise(
                                item.lineTotalInPaise,
                              ),
                              style: ChTypography.titleMedium(
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => ref
                                .read(cartProvider.notifier)
                                .decrementOrRemove(item.service.id),
                          ),
                          Text(
                            '${item.quantity}',
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => ref
                                .read(cartProvider.notifier)
                                .addOrIncrement(item.service),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ChSpacing.gutterSm),
              ],
              const SizedBox(height: ChSpacing.gutterLg),
              ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Visit Address',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'This visit only · Not saved',
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      '${visit.area} · ${visit.addressNote}, ${visit.cityLine}',
                      style: ChTypography.bodyMedium(color: scheme.onSurface),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterLg),
              Text(
                'Schedule Visit',
                style: ChTypography.titleMedium(color: scheme.onSurface),
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              Wrap(
                spacing: ChSpacing.gutterSm,
                children: _dates.map((d) {
                  final selected = d == visit.selectedDate;
                  return ChoiceChip(
                    label: Text(d),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(ephemeralVisitProvider.notifier)
                        .updateSchedule(date: d),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              Wrap(
                spacing: ChSpacing.gutterSm,
                children: _times.map((t) {
                  final selected = t == visit.selectedTime;
                  return ChoiceChip(
                    label: Text(t),
                    selected: selected,
                    onSelected: (_) => ref
                        .read(ephemeralVisitProvider.notifier)
                        .updateSchedule(time: t),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: ChSpacing.section),
              ChCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Booking Summary',
                      style: ChTypography.titleMedium(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    _SummaryRow(
                      'Services subtotal',
                      CurrencyFormatter.formatInrFromPaise(subtotal),
                    ),
                    if (discount > 0) ...[
                      const SizedBox(height: ChSpacing.gutterXs),
                      _SummaryRow(
                        'Bundle savings',
                        '-${CurrencyFormatter.formatInrFromPaise(discount)}',
                      ),
                    ],
                    const SizedBox(height: ChSpacing.gutterXs),
                    const _SummaryRow('Visit & eco supplies', 'Free'),
                    const Divider(height: 24),
                    _SummaryRow(
                      'Total Payable',
                      CurrencyFormatter.formatInrFromPaise(total),
                      bold: true,
                    ),
                    const SizedBox(height: ChSpacing.gutterLg),
                    ChButton(
                      label:
                          'Confirm Booking · ${CurrencyFormatter.formatInrFromPaise(total)}',
                      expanded: true,
                      onPressed: () => context.push(AppRoutes.payment),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = bold
        ? ChTypography.titleMedium(color: scheme.onSurface)
        : ChTypography.bodyMedium(color: scheme.onSurfaceVariant);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
