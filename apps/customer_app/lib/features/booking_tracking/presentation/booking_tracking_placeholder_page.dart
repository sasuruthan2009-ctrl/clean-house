import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class BookingTrackingPlaceholderPage extends StatelessWidget {
  const BookingTrackingPlaceholderPage({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholderPage(
      title: 'Booking Tracking',
      routePath: AppRoutes.trackingPath(bookingId),
      icon: Icons.location_on_outlined,
      summary: 'Live status and specialist dispatch for booking: $bookingId',
    );
  }
}
