import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class PaymentPlaceholderPage extends StatelessWidget {
  const PaymentPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Payment',
      routePath: AppRoutes.payment,
      icon: Icons.payments_outlined,
      summary:
          'One-time checkout flow without stored payment methods or saved '
          'card credentials.',
    );
  }
}
