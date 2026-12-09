import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../features/cart/domain/cart_provider.dart';

/// Exact 5-item Client bottom navigation from the Clean House reference:
/// 1. Home  2. Inbox  3. Order Cart  4. Help  5. Setting
class ChFloatingBottomNav extends ConsumerWidget {
  const ChFloatingBottomNav({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final cartCount = ref.watch(cartProvider).fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ChSpacing.gutterLg,
          0,
          ChSpacing.gutterLg,
          ChSpacing.gutterMd,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.gutterSm,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: ChRadius.xlAll,
                boxShadow: ChShadows.floating,
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavTab(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    selected: currentRoute == AppRoutes.home,
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  _NavTab(
                    icon: Icons.chat_bubble_outline,
                    activeIcon: Icons.chat_bubble,
                    label: 'Inbox',
                    selected: currentRoute == AppRoutes.inbox,
                    onTap: () => context.go(AppRoutes.inbox),
                  ),
                  _NavTab(
                    icon: Icons.shopping_cart_outlined,
                    activeIcon: Icons.shopping_cart,
                    label: 'Order Cart',
                    badgeCount: cartCount,
                    selected: currentRoute == AppRoutes.cart,
                    onTap: () => context.go(AppRoutes.cart),
                  ),
                  _NavTab(
                    icon: Icons.help_outline,
                    activeIcon: Icons.help,
                    label: 'Help',
                    selected: currentRoute == AppRoutes.support,
                    onTap: () => context.go(AppRoutes.support),
                  ),
                  _NavTab(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings,
                    label: 'Setting',
                    selected: currentRoute == AppRoutes.settings,
                    onTap: () => context.go(AppRoutes.settings),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Semantics(
        label: label,
        selected: selected,
        button: true,
        child: Material(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: ChRadius.lgAll,
          child: InkWell(
            borderRadius: ChRadius.lgAll,
            onTap: onTap,
            child: AnimatedContainer(
              duration: ChMotion.stateChange,
              curve: ChMotion.stateChangeCurve,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? activeIcon : icon,
                        size: 20,
                        color: selected
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                      if (badgeCount > 0)
                        Positioned(
                          right: -7,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.primary,
                              borderRadius: ChRadius.fullAll,
                            ),
                            child: Text(
                              '$badgeCount',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? scheme.primary
                                    : scheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ChTypography.labelSmall(
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ).copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
