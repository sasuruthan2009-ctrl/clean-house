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

  static const _times = <String>[
    '09:00 AM',
    '11:30 AM',
    '03:00 PM',
  ];

  static List<String> _upcomingDates() {
    final now = DateTime.now();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return List<String>.generate(3, (index) {
      final d = now.add(Duration(days: index));
      final prefix = index == 0 ? 'Today' : weekdays[d.weekday - 1];
      return '$prefix, ${months[d.month - 1]} ${d.day}';
    });
  }

  Future<void> _editVisitAddress(
    BuildContext context,
    WidgetRef ref,
    EphemeralVisitState current,
  ) async {
    final areaController = TextEditingController(text: current.area);
    final noteController = TextEditingController(text: current.addressNote);
    final cityController = TextEditingController(text: current.cityLine);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterLg,
            ChSpacing.pageMargin,
            MediaQuery.viewInsetsOf(ctx).bottom + ChSpacing.gutterLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Visit Address',
                style: ChTypography.titleLarge(
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: ChSpacing.gutterXs),
              Text(
                'Used only for this booking and never saved to a profile.',
                style: ChTypography.bodySmall(
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: ChSpacing.gutterMd),
              ChTextField(
                controller: areaController,
                label: 'Area / Locality',
                hintText: 'e.g. Jubilee Hills',
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              ChTextField(
                controller: noteController,
                label: 'Building / Flat',
                hintText: 'e.g. Flat 302, Green Park',
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              ChTextField(
                controller: cityController,
                label: 'City & PIN (optional)',
                hintText: 'e.g. Hyderabad',
              ),
              const SizedBox(height: ChSpacing.gutterLg),
              ChButton(
                label: 'Save for This Visit',
                expanded: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        );
      },
    );

    if (saved == true) {
      ref.read(ephemeralVisitProvider.notifier).updateAddress(
            area: areaController.text,
            addressNote: noteController.text,
            cityLine: cityController.text,
          );
    }

    areaController.dispose();
    noteController.dispose();
    cityController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(cartProvider);
    final sync = ref.watch(cartSyncProvider);
    final visit = ref.watch(ephemeralVisitProvider);
    final dates = _upcomingDates();

    final subtotal = items.fold<int>(0, (sum, i) => sum + i.lineTotalInPaise);
    final total = subtotal;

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
              items.isEmpty
                  ? 'No services selected yet'
                  : '${items.length} ${items.length == 1 ? 'service' : 'services'} · Ready to schedule',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            if (sync.errorMessage != null) ...[
              ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: scheme.error, size: 18),
                    const SizedBox(width: ChSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        sync.errorMessage!,
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: sync.isLoading
                          ? null
                          : () => ref
                              .read(cartProvider.notifier)
                              .hydrateAndValidate(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterMd),
            ],
            if (sync.validationNotice != null) ...[
              ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: scheme.primary, size: 18),
                    const SizedBox(width: ChSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        sync.validationNotice!,
                        style: ChTypography.bodySmall(color: scheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterMd),
            ],
            if (sync.isLoading && items.isEmpty)
              const ChCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: ChSpacing.gutterXl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (items.isEmpty)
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
                onTap: () => _editVisitAddress(context, ref, visit),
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
                          visit.hasAddress ? 'Edit · Not saved' : 'Add address',
                          style: ChTypography.bodySmall(
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      visit.hasAddress
                          ? visit.formattedAddress
                          : 'Tap to enter your visit address',
                      style: ChTypography.bodyMedium(
                        color: visit.hasAddress
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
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
                children: dates.map((d) {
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
                      onPressed: () {
                        if (!visit.hasAddress || !visit.hasSchedule) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please enter your visit address and select a date & time.',
                              ),
                            ),
                          );
                          return;
                        }
                        context.push(AppRoutes.payment);
                      },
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
