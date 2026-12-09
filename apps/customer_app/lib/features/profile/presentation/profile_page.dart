import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../authentication/domain/auth_provider.dart';
import '../../cart/domain/cart_provider.dart';
import '../domain/profile_models.dart';
import '../domain/profile_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final session = ref.watch(customerSessionProvider);
    final bookingsAsync = ref.watch(authorizedBookingsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: ChSpacing.pagePadding,
          children: [
            _SessionHeaderCard(session: session),
            const SizedBox(height: ChSpacing.section),
            Text(
              'My Bookings',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            _BookingsSection(
              session: session,
              bookingsAsync: bookingsAsync,
            ),
            const SizedBox(height: ChSpacing.section),
            Text(
              'Support & Settings',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            _ProfileActionTile(
              icon: Icons.login,
              title: session.isGuest ? 'Sign In / Switch Role' : 'Account Access',
              subtitle: 'Client, Worker, or Admin login via Supabase Auth',
              onTap: () => context.push(AppRoutes.login),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            _ProfileActionTile(
              icon: Icons.smart_toy_outlined,
              title: 'AI Support Assistant',
              subtitle: 'Ask about services, booking & policies',
              onTap: () => context.push(AppRoutes.supportChat),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            _ProfileActionTile(
              icon: Icons.support_agent_outlined,
              title: 'Help & Support',
              subtitle: 'Track a guest booking by code',
              onTap: () => context.push(AppRoutes.support),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            _ProfileActionTile(
              icon: Icons.palette_outlined,
              title: 'App Settings',
              subtitle: 'Light, Dark, or System theme',
              onTap: () => context.push(AppRoutes.settings),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            _ProfileActionTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'Zero saved addresses or payment credentials',
              onTap: () => _showInfoDialog(
                context,
                title: 'Privacy Policy',
                body:
                    'Clean House uses a privacy-first guest booking model. '
                    'We do not require customer registration and do not '
                    'persistently store home addresses, saved cards, or CVV '
                    'credentials on your device.',
              ),
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            _ProfileActionTile(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              subtitle: 'Service guidelines & guest checkout terms',
              onTap: () => _showInfoDialog(
                context,
                title: 'Terms & Conditions',
                body:
                    'Bookings are scheduled per visit using verified cleaning '
                    'specialists. Cancellations and rescheduling policies are '
                    'confirmed during booking checkout.',
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            ChButton(
              label: session.isAuthenticated ? 'Sign Out' : 'End Guest Session',
              variant: ChButtonVariant.outlined,
              icon: Icons.logout,
              expanded: true,
              onPressed: () async {
                await ref.read(customerSessionProvider.notifier).endSession();
                await ref.read(authSessionProvider.notifier).signOut();
                ref.invalidate(cartProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        session.isAuthenticated
                            ? 'Signed out successfully.'
                            : 'Guest session cleared.',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SessionHeaderCard extends StatelessWidget {
  const _SessionHeaderCard({required this.session});

  final CustomerSessionState session;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChCard(
      elevated: true,
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            child: Text(
              session.initials,
              style: ChTypography.titleLarge(color: scheme.onPrimary),
            ),
          ),
          const SizedBox(width: ChSpacing.gutterLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.effectiveName,
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  session.isGuest
                      ? 'Privacy-first · No personal data stored'
                      : (session.sessionDetail ?? 'Authenticated session'),
                  style: ChTypography.bodySmall(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ChSpacing.gutterMd,
              vertical: ChSpacing.gutterXs,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: ChRadius.fullAll,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Text(
              session.isGuest ? 'Guest' : 'Verified',
              style: ChTypography.labelSmall(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingsSection extends StatelessWidget {
  const _BookingsSection({
    required this.session,
    required this.bookingsAsync,
  });

  final CustomerSessionState session;
  final AsyncValue<List<AuthorizedBookingSummary>> bookingsAsync;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (session.isGuest) {
      return ChCard(
        backgroundColor: scheme.surfaceContainerLow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No persistent booking history in guest mode',
              style: ChTypography.titleSmall(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Guest bookings are never tied to a stored profile. Use your '
              'booking code in Help & Support to track an active visit.',
              style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            ChButton(
              label: 'Track by Booking Code',
              variant: ChButtonVariant.secondary,
              onPressed: () => context.push(AppRoutes.support),
            ),
          ],
        ),
      );
    }

    return bookingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => ChCard(
        child: Text(
          err.toString(),
          style: ChTypography.bodyMedium(color: scheme.error),
        ),
      ),
      data: (bookings) {
        if (bookings.isEmpty) {
          return ChCard(
            backgroundColor: scheme.surfaceContainerLow,
            child: Text(
              'No bookings found for this account.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
          );
        }
        return Column(
          children: [
            for (final b in bookings) ...[
              ChCard(
                onTap: () =>
                    context.push(AppRoutes.trackingPath(b.bookingCode)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.serviceTitle,
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          Text(
                            '${b.bookingCode} · ${b.scheduledLabel}',
                            style: ChTypography.bodySmall(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      b.statusLabel,
                      style: ChTypography.labelMedium(color: scheme.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ChSpacing.gutterSm),
            ],
          ],
        );
      },
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: ChSpacing.gutterLg,
        vertical: ChSpacing.gutterMd,
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: scheme.onSurface),
          const SizedBox(width: ChSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ChTypography.titleSmall(color: scheme.onSurface),
                ),
                Text(
                  subtitle,
                  style: ChTypography.bodySmall(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
