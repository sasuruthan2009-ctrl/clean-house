import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../location/presentation/ch_location_map_card.dart';
import '../data/booking_tracking_repository.dart';
import '../domain/booking_tracking_provider.dart';

class BookingTrackingPage extends ConsumerWidget {
  const BookingTrackingPage({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  static int _statusStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'assigned':
      case 'accepted':
        return 1;
      case 'on_the_way':
      case 'arrived':
      case 'service_started':
      case 'in_progress':
      case 'en_route':
        return 2;
      case 'service_completed':
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  static String _formatSchedule(DateTime? dt) {
    if (dt == null) return 'Scheduled time pending';
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day}/${local.month}/${local.year} · $hour:$min $period';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final trackingAsync = ref.watch(bookingTrackingProvider(bookingId));

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: Text(
          bookingId.trim().isEmpty
              ? 'Track Booking'
              : 'Track Booking #${bookingId.trim().toUpperCase()}',
        ),
      ),
      body: trackingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: ChSpacing.pagePadding,
            child: ChCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: scheme.error, size: 32),
                  const SizedBox(height: ChSpacing.gutterSm),
                  Text(
                    err is AppFailure
                        ? err.message
                        : 'Unable to load booking details right now.',
                    style: ChTypography.bodyMedium(color: scheme.onSurface),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ChSpacing.gutterMd),
                  ChButton(
                    label: 'Retry',
                    onPressed: () =>
                        ref.invalidate(bookingTrackingProvider(bookingId)),
                  ),
                ],
              ),
            ),
          ),
        ),
        data: (details) {
          if (details == null) {
            return _EmptyTrackingView(
              title: 'Booking not found',
              subtitle:
                  'No booking matched reference "$bookingId". Double-check your booking code or create a support ticket.',
            );
          }
          if (!details.authorized) {
            return const _EmptyTrackingView(
              title: 'Sign in required',
              subtitle:
                  'For your privacy, booking details are only shown to the verified booking owner.',
            );
          }
          return _PopulatedTrackingView(details: details);
        },
      ),
    );
  }
}

class _EmptyTrackingView extends StatelessWidget {
  const _EmptyTrackingView({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: ChSpacing.pagePadding,
        child: ChCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                size: 36,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: ChSpacing.gutterSm),
              Text(
                title,
                style: ChTypography.titleMedium(color: scheme.onSurface),
              ),
              const SizedBox(height: ChSpacing.gutterXs),
              Text(
                subtitle,
                style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ChSpacing.gutterLg),
              ChButton(
                label: 'Back to Help',
                variant: ChButtonVariant.outlined,
                expanded: true,
                onPressed: () => context.go(AppRoutes.support),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopulatedTrackingView extends StatelessWidget {
  const _PopulatedTrackingView({required this.details});

  final BookingTrackingDetails details;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeStep = BookingTrackingPage._statusStepIndex(details.status);
    final steps = <(String title, String subtitle, bool done)>[
      ('Booking Confirmed', details.serviceTitle, activeStep >= 0),
      (
        'Team Assigned',
        details.assignedWorker ?? 'Awaiting team assignment',
        activeStep >= 1,
      ),
      (
        'Visit in Progress',
        BookingTrackingPage._formatSchedule(details.scheduledAt),
        activeStep >= 2,
      ),
      (
        'Service Completed',
        'Total ${CurrencyFormatter.formatInrFromPaise(details.totalAmountPaise)}',
        activeStep >= 3,
      ),
    ];

    return ListView(
      padding: ChSpacing.pagePadding,
      children: [
        ChLocationMapCard(
          locationLabel: details.addressArea.isNotEmpty
              ? details.addressArea
              : 'Service location',
          statusLabel: details.status.toUpperCase(),
          showNavigationButton: details.addressArea.isNotEmpty,
        ),
        const SizedBox(height: ChSpacing.section),
        Text(
          'Visit Progress · Step ${activeStep + 1} of 4',
          style: ChTypography.titleMedium(color: scheme.onSurface),
        ),
        const SizedBox(height: ChSpacing.gutterMd),
        ChCard(
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      steps[i].$3
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: steps[i].$3
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: ChSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            steps[i].$1,
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          Text(
                            steps[i].$2,
                            style: ChTypography.bodySmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (i < steps.length - 1) const Divider(height: 20),
              ],
            ],
          ),
        ),
        if (details.assignedWorker != null) ...[
          const SizedBox(height: ChSpacing.gutterLg),
          ChCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Icon(Icons.person_outline, color: scheme.primary),
                ),
                const SizedBox(width: ChSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details.assignedWorker!,
                        style: ChTypography.titleSmall(color: scheme.onSurface),
                      ),
                      Text(
                        'Assigned Cleaning Specialist',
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
        ],
        const SizedBox(height: ChSpacing.section),
        ChButton(
          label: 'Back to Home',
          variant: ChButtonVariant.outlined,
          expanded: true,
          onPressed: () => context.go(AppRoutes.home),
        ),
      ],
    );
  }
}
