import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class BookingPlaceholderPage extends StatelessWidget {
  const BookingPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Booking',
      routePath: AppRoutes.booking,
      icon: Icons.calendar_today_outlined,
      summary:
          'Privacy-first guest booking flow (no persistent customer profile '
          'or saved address book).',
    );
  }
}
