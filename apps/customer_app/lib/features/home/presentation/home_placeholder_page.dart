import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/feature_placeholder_page.dart';

class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final destinations = <(String label, String route, IconData icon)>[
      ('Services Catalog', AppRoutes.services, Icons.grid_view_outlined),
      (
        'Service Details (sample)',
        AppRoutes.serviceDetailsPath('deep-cleaning'),
        Icons.info_outline,
      ),
      ('Search & Location', AppRoutes.search, Icons.search),
      ('Cart', AppRoutes.cart, Icons.shopping_bag_outlined),
      ('Guest Booking', AppRoutes.booking, Icons.calendar_today_outlined),
      ('Payment', AppRoutes.payment, Icons.payments_outlined),
      (
        'Booking Tracking (sample)',
        AppRoutes.trackingPath('CH-1001'),
        Icons.location_on_outlined,
      ),
      ('Support', AppRoutes.support, Icons.support_agent_outlined),
    ];

    return FeaturePlaceholderPage(
      title: 'Clean House',
      routePath: AppRoutes.home,
      icon: Icons.home_outlined,
      showBackButton: false,
      summary:
          'Privacy-first residential cleaning booking platform. '
          'Customer Home architecture shell.',
      extraContent: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Configured Routes', style: textTheme.titleMedium),
          const SizedBox(height: ChSpacing.gutterMd),
          for (final item in destinations) ...[
            ChCard(
              onTap: () => context.push(item.$2),
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.gutterLg,
                vertical: ChSpacing.gutterMd,
              ),
              child: Row(
                children: [
                  Icon(item.$3, size: 20),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$1, style: textTheme.titleSmall),
                        Text(
                          item.$2,
                          style: ChTypography.monoSmall(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
          ],
        ],
      ),
    );
  }
}
