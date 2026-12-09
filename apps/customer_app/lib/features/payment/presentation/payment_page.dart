import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../cart/domain/cart_provider.dart';

class PaymentPage extends ConsumerWidget {
  const PaymentPage({super.key});

  static const _methods = <(String id, String title, String subtitle, IconData icon)>[
    ('upi', 'UPI / Instant Pay', 'Pay directly from your UPI app', Icons.qr_code_2),
    ('card', 'Credit / Debit Card', 'Secure external payment-provider checkout', Icons.credit_card),
    ('cod', 'Pay on Visit', 'Cash or UPI after completion', Icons.payments_outlined),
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
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Payment & Checkout')),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(ChSpacing.pageMargin),
          child: ChButton(
            label: 'Pay ${CurrencyFormatter.formatInrFromPaise(total)}',
            expanded: true,
            onPressed: () => context.go(AppRoutes.trackingPath('CH-4829')),
          ),
        ),
      ),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          ChCard(
            elevated: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order Summary',
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterXs),
                Text(
                  '${visit.selectedDate} · ${visit.selectedTime}',
                  style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                ),
                Text(
                  '${visit.area} · ${visit.addressNote}',
                  style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                ),
                const Divider(height: 24),
                for (final item in items) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.service.title} × ${item.quantity}',
                          style: ChTypography.bodyMedium(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatInrFromPaise(
                          item.lineTotalInPaise,
                        ),
                        style: ChTypography.bodyMedium(color: scheme.onSurface),
                      ),
                    ],
                  ),
                  const SizedBox(height: ChSpacing.gutterXs),
                ],
                if (discount > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bundle Discount',
                        style: ChTypography.bodyMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '-${CurrencyFormatter.formatInrFromPaise(discount)}',
                        style: ChTypography.bodyMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Payable',
                      style: ChTypography.titleMedium(color: scheme.onSurface),
                    ),
                    Text(
                      CurrencyFormatter.formatInrFromPaise(total),
                      style: ChTypography.titleLarge(color: scheme.onSurface),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Payment Method',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          for (final method in _methods) ...[
            ChCard(
              backgroundColor: visit.paymentMethod == method.$1
                  ? scheme.surface
                  : scheme.surfaceContainerLow,
              elevated: visit.paymentMethod == method.$1,
              onTap: () => ref
                  .read(ephemeralVisitProvider.notifier)
                  .updatePaymentMethod(method.$1),
              child: Row(
                children: [
                  Icon(method.$4, color: scheme.primary),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          method.$2,
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          method.$3,
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    visit.paymentMethod == method.$1
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
          ],
          const SizedBox(height: ChSpacing.gutterLg),
          ChCard(
            backgroundColor: scheme.surfaceContainerLow,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: ChSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'Your privacy matters. Clean House does not store your card '
                    'details or payment credentials. Guest checkout · Free '
                    'cancellation up to 2 hrs prior.',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
