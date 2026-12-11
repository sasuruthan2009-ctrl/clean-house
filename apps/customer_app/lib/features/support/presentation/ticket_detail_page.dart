import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/support_models.dart';
import '../domain/support_provider.dart';

class TicketDetailPage extends ConsumerStatefulWidget {
  const TicketDetailPage({
    super.key,
    required this.ticketId,
    this.initialTicket,
  });

  final String ticketId;
  final SupportTicket? initialTicket;

  @override
  ConsumerState<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends ConsumerState<TicketDetailPage> {
  final _replyController = TextEditingController();
  bool _sending = false;
  bool _reopening = false;
  String? _actionError;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _sending = true;
      _actionError = null;
    });
    try {
      await ref.read(supportRepositoryProvider).sendTicketMessage(
            ticketId: widget.ticketId,
            body: text,
          );
      _replyController.clear();
      ref.invalidate(ticketMessagesProvider(widget.ticketId));
      ref.invalidate(mySupportTicketsProvider);
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _actionError = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _reopen() async {
    if (_reopening) return;
    setState(() {
      _reopening = true;
      _actionError = null;
    });
    try {
      await ref.read(supportRepositoryProvider).reopenTicket(widget.ticketId);
      ref.invalidate(mySupportTicketsProvider);
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _actionError = e.message);
    } finally {
      if (mounted) setState(() => _reopening = false);
    }
  }

  static String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ticketsAsync = ref.watch(mySupportTicketsProvider);
    final messagesAsync = ref.watch(ticketMessagesProvider(widget.ticketId));

    final ticket = ticketsAsync.valueOrNull?.cast<SupportTicket?>().firstWhere(
          (t) => t?.id == widget.ticketId,
          orElse: () => widget.initialTicket,
        ) ??
        widget.initialTicket;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: Text(ticket?.ticketRef ?? 'Support Ticket'),
      ),
      body: Column(
        children: [
          if (ticket != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ChSpacing.pageMargin,
                ChSpacing.gutterSm,
                ChSpacing.pageMargin,
                0,
              ),
              child: ChCard(
                backgroundColor: scheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            ticket.subject,
                            style: ChTypography.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        Chip(label: Text(ticket.status)),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterXs),
                    Text(
                      '${ticket.category}'
                      '${ticket.bookingCode != null ? ' · ${ticket.bookingCode}' : ''}',
                      style: ChTypography.bodySmall(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (ticket.status == 'Resolved') ...[
                      const SizedBox(height: ChSpacing.gutterSm),
                      ChButton(
                        label: 'Reopen Ticket',
                        variant: ChButtonVariant.outlined,
                        isLoading: _reopening,
                        onPressed: _reopening ? null : _reopen,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (_actionError != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.pageMargin,
                vertical: ChSpacing.gutterXs,
              ),
              child: Text(
                _actionError!,
                style: ChTypography.bodySmall(color: scheme.error),
              ),
            ),
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: ChSpacing.pagePadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        err is AppFailure
                            ? err.message
                            : 'Unable to load conversation.',
                        style: ChTypography.bodyMedium(color: scheme.error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: ChSpacing.gutterSm),
                      ChButton(
                        label: 'Retry',
                        onPressed: () => ref.invalidate(
                          ticketMessagesProvider(widget.ticketId),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet.',
                      style: ChTypography.bodyMedium(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: ChSpacing.pagePadding,
                  itemCount: messages.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: ChSpacing.gutterSm),
                  itemBuilder: (context, index) {
                    final m = messages[index];
                    final isSupport = m.isSupportReply;
                    return Align(
                      alignment: isSupport
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: ChCard(
                          backgroundColor: isSupport
                              ? scheme.surfaceContainerLow
                              : scheme.primary,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.senderLabel} · ${_formatTime(m.createdAt)}',
                                style: ChTypography.labelSmall(
                                  color: isSupport
                                      ? scheme.onSurfaceVariant
                                      : scheme.onPrimary
                                          .withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.body,
                                style: ChTypography.bodyMedium(
                                  color: isSupport
                                      ? scheme.onSurface
                                      : scheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (ticket?.status != 'Closed')
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ChSpacing.pageMargin,
                  ChSpacing.gutterXs,
                  ChSpacing.pageMargin,
                  ChSpacing.gutterMd,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _replyController,
                        decoration: const InputDecoration(
                          hintText: 'Write a reply...',
                        ),
                      ),
                    ),
                    const SizedBox(width: ChSpacing.gutterSm),
                    IconButton.filled(
                      onPressed: _sending ? null : _sendReply,
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
