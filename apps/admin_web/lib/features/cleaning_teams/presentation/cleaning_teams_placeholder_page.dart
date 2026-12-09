import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class CleaningTeamsPlaceholderPage extends StatelessWidget {
  const CleaningTeamsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Cleaning Teams',
      routePath: AdminRoutes.workers,
      icon: Icons.groups_outlined,
      summary: 'Manage verified cleaning specialists, teams, and availability.',
    );
  }
}
