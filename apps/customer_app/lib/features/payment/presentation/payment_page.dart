import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../cart/data/cart_repository.dart';
import '../../cart/domain/cart_provider.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  static const _methods = <(String id, String title, String subtitle, IconData icon)>[
    ('upi', 'UPI / Instant Pay', 'Pay directly from your UPI app', Icons.qr_code_2),
    ('card', 'Credit / Debit Card', 'Secure external payment-provider checkout', Icons.credit_card),
    ('cod', 'Pay on Visit', 'Cash or UPI after completion', Icons.payments_outlined),
  ];

  bool _submitting = false;
  String? _errorText;

  DateTime _resolveScheduledAt(EphemeralVisitState visit) {
    final now = DateTime.now();
    var dayOffset = 0;
    if (!visit.selectedDate.startsWith('Today')) {
      dayOffset = 1;
    }
    var hour = 11;
    var minute = 30;
    if (visit.selectedTime.startsWith('09:00')) {
      hour = 9;
      minute = 0;
    } else if (visit.selectedTime.startsWith('03:00')) {
      hour = 15;
      minute = 0;
    }
    final target = now.add(Duration(days: dayOffset));
    return DateTime(target.year, target.month, target.day, hour, minute);
  }

  Future<void> _confirmAndPay(
    List<SessionCartItem> items,
    EphemeralVisitState visit,
    int totalPaise,
  ) async {
    if (_submitting || items.isEmpty) return;

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      final result = await ref.read(cartRepositoryProvider).createValidatedBooking(
            items: items
                .map((i) => (serviceId: i.service.id, quantity: i.quantity))
                .toList(),
            ephemeralAddress: visit.toAddressJson(),
            scheduledAt: _resolveScheduledAt(visit),
            expectedTotalPaise: totalPaise,
          );

      await ref.read(cartProvider.notifier).clearCart();
      if (!mounted) return;
      context.go(AppRoutes.trackingPath(result.bookingCode));
    } on BookingPriceChangedFailure catch (e) {
      await ref.read(cartProvider.notifier).hydrateAndValidate();
      if (!mounted) return;
      setState(() => _errorText = e.message);
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorText = 'Something went wrong. Please try again later.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(cartProvider);
    final visit = ref.watch(ephemeralVisitProvider);

    final subtotal = items.fold<int>(0, (sum, i) => sum + i.lineTotalInPaise);
    final total = subtotal;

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
            isLoading: _submitting,
            onPressed: items.isEmpty || _submitting
                ? null
                : () => _confirmAndPay(items, visit, total),
          ),
        ),
      ),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          if (_errorText != null) ...[
            ChCard(
              backgroundColor: scheme.surfaceContainerLow,
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: scheme.error, size: 18),
                  const SizedBox(width: ChSpacing.gutterSm),
                  Expanded(
                    child: Text(
                      _errorText!,
                      style: ChTypography.bodySmall(color: scheme.error),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
          ],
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
                if (visit.hasSchedule)
                  Text(
                    '${visit.selectedDate} · ${visit.selectedTime}',
                    style:
                        ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                  ),
                if (visit.hasAddress)
                  Text(
                    visit.formattedAddress,
                    style:
                        ChTypography.bodySmall(color: scheme.onSurfaceVariant),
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
                Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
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
