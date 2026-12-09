import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../location/presentation/ch_location_map_card.dart';

class BookingTrackingPage extends StatelessWidget {
  const BookingTrackingPage({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  static const _steps = <(String title, String subtitle, String time, bool done)>[
    ('Booking Confirmed', 'Order received & slot reserved', '10:32 AM', true),
    ('Team Assigned', 'Rajesh Kumar & 2 specialists', '10:45 AM', true),
    ('On the Way', '2.4 km away · Arriving 11:25 AM', 'Active', true),
    ('Service Completed', 'Final walkthrough & checklist', 'Est. 3:30 PM', false),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: Text('Live Tracking #$bookingId'),
      ),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          ChLocationMapCard(
            locationLabel: 'RN Colony · Oakwood Residency',
            statusLabel: '18 mins · 11:25 AM',
            showNavigationButton: true,
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'Visit Progress · Step 3 of 4',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
          ChCard(
            child: Column(
              children: [
                for (var i = 0; i < _steps.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _steps[i].$4
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: _steps[i].$4
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: ChSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _steps[i].$1,
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              _steps[i].$2,
                              style: ChTypography.bodySmall(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _steps[i].$3,
                        style: ChTypography.labelSmall(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (i < _steps.length - 1) const Divider(height: 20),
                ],
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          ChCard(
            child: Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/service-detail-2.jpg',
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: ChSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rajesh Kumar',
                        style: ChTypography.titleSmall(color: scheme.onSurface),
                      ),
                      Text(
                        'Lead Specialist · 4.9 ★ · 180+ visits',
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
          ChButton(
            label: 'Back to Home',
            variant: ChButtonVariant.outlined,
            expanded: true,
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}
