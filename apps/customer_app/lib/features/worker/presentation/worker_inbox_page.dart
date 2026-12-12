import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inbox/domain/inbox_provider.dart';
import 'widgets/worker_duty_header.dart';
import 'worker_shell.dart';

class WorkerInboxPage extends ConsumerWidget {
  const WorkerInboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final threadsAsync = ref.watch(conversationsProvider);

    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );

    return WorkerShell(
      currentRoute: AppRoutes.workerInbox,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            const WorkerDutyHeader(subtitleLabel: 'Worker Inbox'),
            const SizedBox(height: ChSpacing.gutterMd),
            Text(
              'Inbox',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'Client & dispatch messages.',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            threadsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: ChSpacing.section),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Container(
                padding: const EdgeInsets.all(ChSpacing.gutterMd),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: ChRadius.lgAll,
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Unable to load messages right now.',
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(conversationsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (threads) {
                if (threads.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(ChSpacing.gutterLg),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: ChRadius.lgAll,
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 28,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: ChSpacing.gutterSm),
                        Text(
                          'No messages yet',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'No assigned client or administrative messages.',
                          textAlign: TextAlign.center,
                          style: ChTypography.bodySmall(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final t in threads) ...[
                      InkWell(
                        borderRadius: ChRadius.lgAll,
                        onTap: () =>
                            context.push(AppRoutes.conversationPath(t.id)),
                        child: Container(
                          padding: const EdgeInsets.all(ChSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: ChRadius.lgAll,
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerLow,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.chat_outlined,
                                  size: 18,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: ChSpacing.gutterMd),
                              Expanded(
                                child: Text(
                                  t.title,
                                  style: ChTypography.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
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
