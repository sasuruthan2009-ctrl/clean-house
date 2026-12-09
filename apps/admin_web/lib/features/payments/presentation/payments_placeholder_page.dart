import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/admin_module_placeholder_page.dart';

class PaymentsPlaceholderPage extends StatelessWidget {
  const PaymentsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminModulePlaceholderPage(
      title: 'Payments',
      routePath: AdminRoutes.payments,
      icon: Icons.payments_outlined,
      summary: 'Review transaction records and settlement status.',
    );
  }
}
