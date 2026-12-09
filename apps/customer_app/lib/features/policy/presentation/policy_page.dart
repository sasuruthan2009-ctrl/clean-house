import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/policy_provider.dart';

class PolicyPage extends ConsumerWidget {
  const PolicyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final policiesAsync = ref.watch(policiesProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Policies & Terms')),
      body: policiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (policies) => ListView.separated(
          padding: ChSpacing.pagePadding,
          itemCount: policies.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: ChSpacing.gutterSm),
          itemBuilder: (context, index) {
            final policy = policies[index];
            return ChCard(
              padding: EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: ExpansionTile(
                title: Text(
                  policy.title,
                  style: ChTypography.titleSmall(color: scheme.onSurface),
                ),
                subtitle: Text(
                  policy.summary,
                  style: ChTypography.bodySmall(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  ChSpacing.gutterLg,
                  0,
                  ChSpacing.gutterLg,
                  ChSpacing.gutterLg,
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      policy.content,
                      style: ChTypography.bodyMedium(color: scheme.onSurface),
                    ),
                  ),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}
