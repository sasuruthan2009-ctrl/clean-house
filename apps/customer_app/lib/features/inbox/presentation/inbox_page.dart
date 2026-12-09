import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';
import '../../authentication/domain/auth_provider.dart';
import '../domain/inbox_provider.dart';

class InboxPage extends ConsumerWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(authSessionProvider);
    final threadsAsync = ref.watch(conversationsProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: scheme.surface,
      bottomNavigationBar: const ChFloatingBottomNav(
        currentRoute: AppRoutes.inbox,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterLg,
            ChSpacing.pageMargin,
            116,
          ),
          children: [
            Text(
              'Inbox',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'Worker & support conversations for your bookings',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            if (!auth.isAuthenticated)
              ChCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sign in to access booking conversations',
                      style: ChTypography.titleSmall(color: scheme.onSurface),
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      'Conversations with assigned workers and support are '
                      'restricted to authorized booking participants.',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    Row(
                      children: [
                        Expanded(
                          child: ChButton(
                            label: 'Sign In',
                            onPressed: () => context.push(AppRoutes.login),
                          ),
                        ),
                        const SizedBox(width: ChSpacing.gutterSm),
                        Expanded(
                          child: ChButton(
                            label: 'AI Support',
                            variant: ChButtonVariant.outlined,
                            onPressed: () =>
                                context.push(AppRoutes.supportChat),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              threadsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => ChCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        err.toString(),
                        style: ChTypography.bodyMedium(color: scheme.error),
                      ),
                      const SizedBox(height: ChSpacing.gutterSm),
                      ChButton(
                        label: 'Retry',
                        variant: ChButtonVariant.outlined,
                        onPressed: () => ref.invalidate(conversationsProvider),
                      ),
                    ],
                  ),
                ),
                data: (threads) {
                  if (threads.isEmpty) {
                    return ChCard(
                      backgroundColor: scheme.surfaceContainerLow,
                      child: Text(
                        'No active conversations yet. Conversations appear '
                        'when a worker is assigned to your booking or you '
                        'open a support ticket.',
                        style: ChTypography.bodyMedium(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final thread in threads) ...[
                        ChCard(
                          onTap: () => context.push(
                            AppRoutes.conversationPath(thread.id),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: scheme.surfaceContainer,
                                child: Icon(
                                  thread.isSupport
                                      ? Icons.support_agent_outlined
                                      : Icons.cleaning_services_outlined,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(width: ChSpacing.gutterMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      thread.title,
                                      style: ChTypography.titleSmall(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    if (thread.lastMessage != null)
                                      Text(
                                        thread.lastMessage!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: ChTypography.bodySmall(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (thread.unreadCount > 0)
                                CircleAvatar(
                                  radius: 10,
                                  backgroundColor: scheme.primary,
                                  child: Text(
                                    '${thread.unreadCount}',
                                    style: ChTypography.labelSmall(
                                      color: scheme.onPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: ChSpacing.gutterSm),
                      ],
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
