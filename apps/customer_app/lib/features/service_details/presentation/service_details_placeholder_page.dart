import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class ServiceDetailsPlaceholderPage extends StatelessWidget {
  const ServiceDetailsPlaceholderPage({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  @override
  Widget build(BuildContext context) {
    return FeaturePlaceholderPage(
      title: 'Service Details',
      routePath: AppRoutes.serviceDetailsPath(serviceId),
      icon: Icons.info_outline,
      summary: 'Detail view for service ID: $serviceId',
    );
  }
}
