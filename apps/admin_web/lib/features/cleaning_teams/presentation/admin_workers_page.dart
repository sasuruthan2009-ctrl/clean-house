import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../operations/domain/admin_providers.dart';

class AdminWorkersPage extends ConsumerWidget {
  const AdminWorkersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final workersAsync = ref.watch(adminWorkersProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(ChSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Worker Management',
            style: ChTypography.headlineMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          workersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ChCard(child: Text(e.toString())),
            data: (workers) {
              if (workers.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Text(
                    'No worker records loaded. Connect Supabase with admin '
                    'credentials to view and approve worker accounts.',
                    style: ChTypography.bodyMedium(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (final w in workers) ...[
                    ChCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.fullName,
                                  style: ChTypography.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Area: ${w.serviceArea} · '
                                  '${w.isAvailable ? 'Available' : 'Unavailable'}',
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: w.isApproved,
                            onChanged: (val) async {
                              try {
                                await ref
                                    .read(adminRepositoryProvider)
                                    .setWorkerApproval(w.id, val);
                                ref.invalidate(adminWorkersProvider);
                              } on AppFailure catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.message)),
                                  );
                                }
                              }
                            },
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
    );
  }
}
