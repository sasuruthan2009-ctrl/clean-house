import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class ServicesPlaceholderPage extends StatelessWidget {
  const ServicesPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Services',
      routePath: AdminRoutes.services,
      icon: Icons.cleaning_services_outlined,
      summary: 'Configure residential cleaning services, pricing, and durations.',
    );
  }
}
