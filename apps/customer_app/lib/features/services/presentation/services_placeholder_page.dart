import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class ServicesPlaceholderPage extends StatelessWidget {
  const ServicesPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Services',
      routePath: AppRoutes.services,
      icon: Icons.grid_view_outlined,
      summary: 'Residential cleaning categories and service catalog.',
    );
  }
}
