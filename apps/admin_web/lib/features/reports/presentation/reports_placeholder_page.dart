import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class ReportsPlaceholderPage extends StatelessWidget {
  const ReportsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Reports',
      routePath: AdminRoutes.reports,
      icon: Icons.bar_chart_outlined,
      summary: 'Operational metrics, completion rates, and revenue summaries.',
    );
  }
}
