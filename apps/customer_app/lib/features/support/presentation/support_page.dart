import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';
import '../domain/support_provider.dart';

class SupportPage extends ConsumerStatefulWidget {
  const SupportPage({super.key});

  @override
  ConsumerState<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends ConsumerState<SupportPage> {
  final _codeController = TextEditingController();
  String? _trackingInputError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _trackBooking() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(
        () => _trackingInputError = 'Please enter your booking reference.',
      );
      return;
    }
    setState(() => _trackingInputError = null);
    context.push(AppRoutes.trackingPath(code));
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faqsAsync = ref.watch(publishedFaqsProvider);
    final ticketsAsync = ref.watch(mySupportTicketsProvider);

    return Scaffold(
      extendBody: true,
      backgroundColor: scheme.surface,
      bottomNavigationBar: const ChFloatingBottomNav(
        currentRoute: AppRoutes.support,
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
              'Help',
              style: ChTypography.headlineLarge(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterXs),
            Text(
              'AI assistant, FAQs, booking support, and policies',
              style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: ChSpacing.gutterXl),
            ChCard(
              elevated: true,
              onTap: () => context.push(AppRoutes.supportChat),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: ChRadius.baseAll,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.smart_toy_outlined,
                      color: scheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: ChSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Support Assistant',
                          style: ChTypography.titleSmall(
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          'Ask about services, booking & policies',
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
            ),
            const SizedBox(height: ChSpacing.gutterLg),
            ChCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChTextField(
                    controller: _codeController,
                    label: 'Track Booking by Code',
                    hintText: 'Enter booking reference (e.g. CH-A1B2C3)',
                    prefixIcon: const Icon(Icons.confirmation_number_outlined),
                    onChanged: (_) {
                      if (_trackingInputError != null) {
                        setState(() => _trackingInputError = null);
                      }
                    },
                  ),
                  if (_trackingInputError != null) ...[
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      _trackingInputError!,
                      style: ChTypography.bodySmall(color: scheme.error),
                    ),
                  ],
                  const SizedBox(height: ChSpacing.gutterMd),
                  ChButton(
                    label: 'Track Visit',
                    expanded: true,
                    onPressed: _trackBooking,
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Support Tickets',
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.supportCreateTicket),
                  child: const Text('Create Ticket'),
                ),
              ],
            ),
            const SizedBox(height: ChSpacing.gutterSm),
            ticketsAsync.when(
              loading: () => const ChCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: ChSpacing.gutterMd),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (err, _) => ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        err is AppFailure
                            ? err.message
                            : 'Unable to load your support tickets.',
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(mySupportTicketsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (tickets) {
                if (tickets.isEmpty) {
                  return ChCard(
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Text(
                      'No support tickets yet. Need help? Create a ticket anytime.',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final ticket in tickets) ...[
                      ChCard(
                        onTap: () => context.push(
                          AppRoutes.supportTicketDetailPath(ticket.id),
                          extra: ticket,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${ticket.ticketRef} · ${ticket.subject}',
                                    style: ChTypography.titleSmall(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${ticket.category} · Updated ${_formatDate(ticket.updatedAt)}',
                                    style: ChTypography.bodySmall(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Chip(label: Text(ticket.status)),
                          ],
                        ),
                      ),
                      const SizedBox(height: ChSpacing.gutterSm),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: ChSpacing.section),
            Text(
              'Frequently Asked Questions',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            faqsAsync.when(
              loading: () => const ChCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: ChSpacing.gutterMd),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (err, _) => ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        err is AppFailure
                            ? err.message
                            : 'Unable to load FAQs right now.',
                        style: ChTypography.bodySmall(color: scheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(publishedFaqsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (faqs) {
                if (faqs.isEmpty) {
                  return ChCard(
                    backgroundColor: scheme.surfaceContainerLow,
                    child: Text(
                      'No FAQs are published yet.',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final faq in faqs) ...[
                      ChCard(
                        padding: EdgeInsets.zero,
                        child: Material(
                          color: Colors.transparent,
                          child: ExpansionTile(
                            title: Text(
                              faq.question,
                              style: ChTypography.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              ChSpacing.gutterLg,
                              0,
                              ChSpacing.gutterLg,
                              ChSpacing.gutterMd,
                            ),
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  faq.answer,
                                  style: ChTypography.bodySmall(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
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
            const SizedBox(height: ChSpacing.gutterMd),
            Row(
              children: [
                Expanded(
                  child: ChButton(
                    label: 'Policies & Terms',
                    variant: ChButtonVariant.outlined,
                    onPressed: () => context.push(AppRoutes.policy),
                  ),
                ),
                const SizedBox(width: ChSpacing.gutterSm),
                Expanded(
                  child: ChButton(
                    label: 'Contact Support',
                    variant: ChButtonVariant.secondary,
                    onPressed: () =>
                        context.push(AppRoutes.supportCreateTicket),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
