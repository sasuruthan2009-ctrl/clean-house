import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inbox/domain/inbox_provider.dart';
import 'worker_shell.dart';

class WorkerInboxPage extends ConsumerWidget {
  const WorkerInboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final threadsAsync = ref.watch(conversationsProvider);

    return WorkerShell(
      currentRoute: AppRoutes.workerInbox,
      title: 'Worker Inbox',
      body: threadsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (threads) {
          if (threads.isEmpty) {
            return Center(
              child: Padding(
                padding: ChSpacing.pagePadding,
                child: Text(
                  'No assigned client or administrative messages.',
                  style: ChTypography.bodyMedium(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: ChSpacing.pagePadding,
            itemCount: threads.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: ChSpacing.gutterSm),
            itemBuilder: (context, index) {
              final t = threads[index];
              return ChCard(
                onTap: () => context.push(AppRoutes.conversationPath(t.id)),
                child: Text(
                  t.title,
                  style: ChTypography.titleSmall(color: scheme.onSurface),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
