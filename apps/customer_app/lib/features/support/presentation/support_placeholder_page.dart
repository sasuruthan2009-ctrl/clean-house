import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class SupportPlaceholderPage extends StatelessWidget {
  const SupportPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Support',
      routePath: AppRoutes.support,
      icon: Icons.support_agent_outlined,
      summary: 'Booking help, FAQs, and customer support channels.',
    );
  }
}
