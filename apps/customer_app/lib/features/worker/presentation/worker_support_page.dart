import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../support/domain/support_provider.dart';

class WorkerSupportPage extends ConsumerStatefulWidget {
  const WorkerSupportPage({super.key});

  @override
  ConsumerState<WorkerSupportPage> createState() => _WorkerSupportPageState();
}

class _WorkerSupportPageState extends ConsumerState<WorkerSupportPage> {
  static const _workerIssueMap = <String, String>{
    'Assignment Issue': 'Booking Issue',
    'Payment Issue': 'Payment Issue',
    'Schedule Issue': 'Booking Issue',
    'Customer/Service Issue': 'Service Quality',
    'App or Technical Issue': 'App / Technical Issue',
    'Other': 'Other',
  };

  final _subjectCtrl = TextEditingController();
  final _bookingCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _selectedLabel = 'Assignment Issue';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _bookingCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final ticket = await ref.read(supportRepositoryProvider).createTicket(
            subject: _subjectCtrl.text,
            category: _workerIssueMap[_selectedLabel] ?? 'Other',
            description: _descCtrl.text,
            bookingCode: _bookingCtrl.text,
          );
      _subjectCtrl.clear();
      _bookingCtrl.clear();
      _descCtrl.clear();
      ref.invalidate(mySupportTicketsProvider);
      if (!mounted) return;
      context.push(
        AppRoutes.supportTicketDetailPath(ticket.id),
        extra: ticket,
      );
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ticketsAsync = ref.watch(mySupportTicketsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Worker Support')),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          Text(
            "We're here to help.",
            style: ChTypography.headlineSmall(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          Text(
            'Private · Only your submitted tickets are visible here.',
            style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          if (_error != null) ...[
            ChCard(
              backgroundColor: scheme.surfaceContainerLow,
              child: Text(
                _error!,
                style: ChTypography.bodySmall(color: scheme.error),
              ),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
          ],
          ChCard(
            elevated: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create Support Ticket',
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                DropdownButtonFormField<String>(
                  initialValue: _selectedLabel,
                  items: _workerIssueMap.keys
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedLabel = v);
                  },
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                ChTextField(
                  controller: _bookingCtrl,
                  label: 'Related booking reference (optional)',
                  hintText: 'e.g. CH-A1B2C3',
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                ChTextField(
                  controller: _subjectCtrl,
                  label: 'Subject',
                  hintText: 'Brief summary',
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Detailed description',
                  ),
                ),
                const SizedBox(height: ChSpacing.gutterLg),
                ChButton(
                  label: 'Submit Ticket',
                  expanded: true,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.section),
          Text(
            'My Support Tickets',
            style: ChTypography.titleMedium(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          ticketsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ChCard(
              child: Text(
                'Unable to load tickets.',
                style: ChTypography.bodySmall(color: scheme.error),
              ),
            ),
            data: (tickets) {
              if (tickets.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Text(
                    'No tickets submitted. When you submit a support request above, you can track updates and admin responses here.',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (final t in tickets) ...[
                    ChCard(
                      onTap: () => context.push(
                        AppRoutes.supportTicketDetailPath(t.id),
                        extra: t,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${t.ticketRef} · ${t.subject}',
                                  style: ChTypography.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  t.category,
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(label: Text(t.status)),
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
