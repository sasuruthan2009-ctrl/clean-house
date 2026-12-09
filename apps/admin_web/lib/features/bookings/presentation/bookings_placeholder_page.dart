import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class BookingsPlaceholderPage extends StatelessWidget {
  const BookingsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Bookings',
      routePath: AdminRoutes.bookings,
      icon: Icons.event_note_outlined,
      summary: 'Manage guest bookings, status transitions, and team assignments.',
    );
  }
}
