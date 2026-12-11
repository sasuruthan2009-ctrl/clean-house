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

  static const _statusFilters = <String>[
    'All',
    'Open',
    'In Progress',
    'Waiting on Customer',
    'Resolved',
  ];

  final _subjectCtrl = TextEditingController();
  final _bookingCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _selectedLabel = 'Assignment Issue';
  String _statusFilter = 'All';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final ticketsAsync = ref.watch(mySupportTicketsProvider);

    final sageBg =
        isDark ? ChColors.darkSageContainer : ChColors.lightSageContainer;
    final sageFg =
        isDark ? ChColors.darkOnSageContainer : ChColors.lightOnSageContainer;
    final cardBg = isDark ? ChColors.darkSurfaceContainerLow : scheme.surface;
    final borderColor = scheme.outlineVariant.withValues(
      alpha: isDark ? 0.55 : 0.75,
    );

    return Scaffold(
      backgroundColor: isDark ? ChColors.darkBackground : ChColors.lightIvory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ChSpacing.pageMargin,
            ChSpacing.gutterMd,
            ChSpacing.pageMargin,
            ChSpacing.section,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  borderRadius: ChRadius.fullAll,
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.workerHome);
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: sageBg,
                    borderRadius: ChRadius.fullAll,
                  ),
                  child: Text(
                    'Private · Your Tickets',
                    style: ChTypography.labelSmall(color: sageFg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            Text(
              'Support',
              style: ChTypography.headlineMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              "We're here to help.",
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterLg),
          Text(
            'Quick Support Categories',
            style: ChTypography.labelLarge(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          Wrap(
            spacing: ChSpacing.gutterSm,
            runSpacing: ChSpacing.gutterXs,
            children: _workerIssueMap.keys.map((label) {
              return ChoiceChip(
                label: Text(label),
                selected: _selectedLabel == label,
                onSelected: (_) => setState(() => _selectedLabel = label),
                showCheckmark: false,
              );
            }).toList(),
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
            Container(
              padding: const EdgeInsets.all(ChSpacing.gutterLg),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: ChRadius.lgAll,
                border: Border.all(color: borderColor),
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create Support Ticket',
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  'Report an operational issue or request assistance.',
                  style: ChTypography.bodySmall(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: ChSpacing.gutterMd),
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
                  hintText: 'Brief summary of the issue',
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
          const SizedBox(height: 2),
          Text(
            'Only your submitted tickets are visible here.',
            style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final st in _statusFilters) ...[
                  ChoiceChip(
                    label: Text(st),
                    selected: _statusFilter == st,
                    onSelected: (_) => setState(() => _statusFilter = st),
                    showCheckmark: false,
                  ),
                  const SizedBox(width: ChSpacing.gutterSm),
                ],
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.gutterMd),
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

              final filtered = _statusFilter == 'All'
                  ? tickets
                  : tickets.where((t) => t.status == _statusFilter).toList();

              if (filtered.isEmpty) {
                return ChCard(
                  backgroundColor: scheme.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No matching tickets',
                        style: ChTypography.titleSmall(color: scheme.onSurface),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _statusFilter = 'All'),
                        child: const Text('Show all'),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  for (final t in filtered) ...[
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
    ),
  );
  }
}
