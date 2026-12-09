import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class SearchPlaceholderPage extends StatelessWidget {
  const SearchPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Search & Location',
      routePath: AppRoutes.search,
      icon: Icons.search,
      summary: 'Service search and ephemeral serviceability location check.',
    );
  }
}
