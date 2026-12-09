import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class PackagesPlaceholderPage extends StatelessWidget {
  const PackagesPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Packages',
      routePath: AdminRoutes.packages,
      icon: Icons.inventory_2_outlined,
      summary: 'Manage multi-visit and bundled cleaning packages.',
    );
  }
}
