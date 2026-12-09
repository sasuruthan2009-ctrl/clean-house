import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class CartPlaceholderPage extends StatelessWidget {
  const CartPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Cart',
      routePath: AppRoutes.cart,
      icon: Icons.shopping_bag_outlined,
      summary: 'Selected cleaning services and packages for this session.',
    );
  }
}
