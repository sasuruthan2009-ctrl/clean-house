import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_support_repository.dart';
import '../domain/admin_support_provider.dart';

class AdminSupportPage extends ConsumerStatefulWidget {
  const AdminSupportPage({super.key});

  @override
  ConsumerState<AdminSupportPage> createState() => _AdminSupportPageState();
}

class _AdminSupportPageState extends ConsumerState<AdminSupportPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _searchController = TextEditingController();
  String? _statusFilter;
  String? _categoryFilter;
  List<AdminTicket> _tickets = const [];
  bool _loadingTickets = false;
  AdminTicket? _selectedTicket;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _loadTickets();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
    setState(() => _loadingTickets = true);
    try {
      final rows = await ref.read(adminSupportRepositoryProvider).fetchTickets(
            status: _statusFilter,
            category: _categoryFilter,
            searchRef: _searchController.text,
          );
      if (!mounted) return;
      setState(() => _tickets = rows);
    } finally {
      if (mounted) setState(() => _loadingTickets = false);
    }
  }

  Future<void> _openFaqDialog([AdminFaqItem? existing]) async {
    final qCtrl = TextEditingController(text: existing?.question ?? '');
    final aCtrl = TextEditingController(text: existing?.answer ?? '');
    final orderCtrl = TextEditingController(
      text: (existing?.displayOrder ?? 1).toString(),
    );
    var category = existing?.category ?? kAdminFaqCategories.first;
    var isPublished = existing?.isPublished ?? true;
    var needsReview = existing?.needsReview ?? false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Create FAQ' : 'Edit FAQ'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChTextField(controller: qCtrl, label: 'Question'),
                  const SizedBox(height: ChSpacing.gutterSm),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: kAdminFaqCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => category = v);
                    },
                  ),
                  const SizedBox(height: ChSpacing.gutterSm),
                  TextFormField(
                    controller: aCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Answer'),
                  ),
                  const SizedBox(height: ChSpacing.gutterSm),
                  ChTextField(
                    controller: orderCtrl,
                    label: 'Display Order',
                    keyboardType: TextInputType.number,
                  ),
                  SwitchListTile(
                    title: const Text('Published'),
                    value: isPublished,
                    onChanged: (v) => setLocal(() => isPublished = v),
                  ),
                  SwitchListTile(
                    title: const Text('Flag for policy review'),
                    value: needsReview,
                    onChanged: (v) => setLocal(() => needsReview = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ChButton(
              label: 'Save',
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (saved == true && qCtrl.text.trim().isNotEmpty) {
      await ref.read(adminSupportRepositoryProvider).upsertFaq(
            id: existing?.id,
            question: qCtrl.text,
            answer: aCtrl.text,
            category: category,
            displayOrder: int.tryParse(orderCtrl.text) ?? 0,
            isPublished: isPublished,
            needsReview: needsReview,
          );
      ref.invalidate(adminFaqsProvider);
    }

    qCtrl.dispose();
    aCtrl.dispose();
    orderCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faqsAsync = ref.watch(adminFaqsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Support Tickets'),
            Tab(text: 'FAQs'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              Padding(
                padding: ChSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: ChSpacing.gutterSm,
                      runSpacing: ChSpacing.gutterSm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          child: ChTextField(
                            controller: _searchController,
                            hintText: 'Search ticket ref (TKT-...)',
                            prefixIcon: const Icon(Icons.search),
                            onChanged: (_) => _loadTickets(),
                          ),
                        ),
                        SizedBox(
                          width: 180,
                          child: DropdownButtonFormField<String?>(
                            initialValue: _statusFilter,
                            hint: const Text('All Statuses'),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('All Statuses'),
                              ),
                              ...kAdminTicketStatuses.map(
                                (s) => DropdownMenuItem<String?>(
                                  value: s,
                                  child: Text(s),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() => _statusFilter = v);
                              _loadTickets();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 210,
                          child: DropdownButtonFormField<String?>(
                            initialValue: _categoryFilter,
                            hint: const Text('All Categories'),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('All Categories'),
                              ),
                              ...kAdminTicketCategories.map(
                                (c) => DropdownMenuItem<String?>(
                                  value: c,
                                  child: Text(c),
                                ),
                              ),
                            ],
                            onChanged: (v) {
                              setState(() => _categoryFilter = v);
                              _loadTickets();
                            },
                          ),
                        ),
                        ChButton(
                          label: 'Refresh',
                          variant: ChButtonVariant.outlined,
                          onPressed: _loadTickets,
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _loadingTickets
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : _tickets.isEmpty
                                    ? ChCard(
                                        child: Center(
                                          child: Text(
                                            'No support tickets match the current filters.',
                                            style: ChTypography.bodyMedium(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      )
                                    : ListView.separated(
                                        itemCount: _tickets.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(
                                          height: ChSpacing.gutterSm,
                                        ),
                                        itemBuilder: (context, index) {
                                          final t = _tickets[index];
                                          return ChCard(
                                            elevated:
                                                _selectedTicket?.id == t.id,
                                            onTap: () => setState(
                                              () => _selectedTicket = t,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        '${t.ticketRef} · ${t.subject}',
                                                        style: ChTypography
                                                            .titleSmall(
                                                          color:
                                                              scheme.onSurface,
                                                        ),
                                                      ),
                                                      Text(
                                                        '${t.category}'
                                                        '${t.bookingCode != null ? ' · Booking ${t.bookingCode}' : ''}',
                                                        style: ChTypography
                                                            .bodySmall(
                                                          color: scheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Chip(label: Text(t.status)),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                          ),
                          if (_selectedTicket != null) ...[
                            const SizedBox(width: ChSpacing.gutterMd),
                            Expanded(
                              flex: 3,
                              child: _TicketAdminInspector(
                                ticket: _selectedTicket!,
                                onUpdated: _loadTickets,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: ChSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Manage Published & Draft FAQs',
                          style: ChTypography.titleMedium(
                            color: scheme.onSurface,
                          ),
                        ),
                        ChButton(
                          label: 'New FAQ',
                          icon: Icons.add,
                          onPressed: () => _openFaqDialog(),
                        ),
                      ],
                    ),
                    const SizedBox(height: ChSpacing.gutterMd),
                    Expanded(
                      child: faqsAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Center(child: Text('$e')),
                        data: (faqs) => ListView.separated(
                          itemCount: faqs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: ChSpacing.gutterSm),
                          itemBuilder: (context, index) {
                            final f = faqs[index];
                            return ChCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${f.displayOrder}. ${f.question}',
                                          style: ChTypography.titleSmall(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        Text(
                                          '${f.category} · ${f.isPublished ? 'Published' : 'Draft'}'
                                          '${f.needsReview ? ' · Needs review' : ''}',
                                          style: ChTypography.bodySmall(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _openFaqDialog(f),
                                  ),
                                  Switch(
                                    value: f.isPublished,
                                    onChanged: (v) async {
                                      await ref
                                          .read(adminSupportRepositoryProvider)
                                          .toggleFaqPublished(f.id, v);
                                      ref.invalidate(adminFaqsProvider);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketAdminInspector extends ConsumerStatefulWidget {
  const _TicketAdminInspector({
    required this.ticket,
    required this.onUpdated,
  });

  final AdminTicket ticket;
  final VoidCallback onUpdated;

  @override
  ConsumerState<_TicketAdminInspector> createState() =>
      _TicketAdminInspectorState();
}

class _TicketAdminInspectorState extends ConsumerState<_TicketAdminInspector> {
  final _replyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  List<AdminTicketMessage> _messages = const [];
  List<AdminInternalNote> _notes = const [];
  List<AdminTicketStatusEntry> _history = const [];

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  @override
  void didUpdateWidget(covariant _TicketAdminInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticket.id != widget.ticket.id) {
      _loadDetails();
    }
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    final repo = ref.read(adminSupportRepositoryProvider);
    final results = await Future.wait([
      repo.fetchMessages(widget.ticket.id),
      repo.fetchInternalNotes(widget.ticket.id),
      repo.fetchStatusHistory(widget.ticket.id),
    ]);
    if (!mounted) return;
    setState(() {
      _messages = results[0] as List<AdminTicketMessage>;
      _notes = results[1] as List<AdminInternalNote>;
      _history = results[2] as List<AdminTicketStatusEntry>;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final repo = ref.read(adminSupportRepositoryProvider);

    return ChCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${widget.ticket.ticketRef} · ${widget.ticket.subject}',
                  style: ChTypography.titleMedium(color: scheme.onSurface),
                ),
              ),
              DropdownButton<String>(
                value: widget.ticket.status,
                items: kAdminTicketStatuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (next) async {
                  if (next == null || next == widget.ticket.status) return;
                  await repo.updateTicketStatus(
                    ticketId: widget.ticket.id,
                    fromStatus: widget.ticket.status,
                    toStatus: next,
                  );
                  widget.onUpdated();
                  await _loadDetails();
                },
              ),
              const SizedBox(width: ChSpacing.gutterSm),
              TextButton(
                onPressed: () async {
                  await repo.assignTicketToSelf(widget.ticket.id);
                  widget.onUpdated();
                },
                child: const Text('Assign to me'),
              ),
            ],
          ),
          const Divider(height: 16),
          Expanded(
            child: ListView(
              children: [
                Text(
                  'Conversation',
                  style: ChTypography.labelLarge(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterXs),
                for (final m in _messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '[${m.senderLabel}] ${m.body}',
                      style: ChTypography.bodySmall(color: scheme.onSurface),
                    ),
                  ),
                const Divider(height: 20),
                Text(
                  'Internal Notes (Admin-Only)',
                  style: ChTypography.labelLarge(color: scheme.onSurface),
                ),
                for (final n in _notes)
                  Text(
                    '• ${n.note}',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const Divider(height: 20),
                Text(
                  'Status History',
                  style: ChTypography.labelLarge(color: scheme.onSurface),
                ),
                for (final h in _history)
                  Text(
                    '${h.fromStatus ?? 'Created'} → ${h.toStatus}',
                    style: ChTypography.bodySmall(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: ChTextField(
                  controller: _replyCtrl,
                  hintText: 'Reply to customer...',
                ),
              ),
              const SizedBox(width: ChSpacing.gutterSm),
              ChButton(
                label: 'Send',
                onPressed: () async {
                  if (_replyCtrl.text.trim().isEmpty) return;
                  await repo.replyToTicket(widget.ticket.id, _replyCtrl.text);
                  _replyCtrl.clear();
                  await _loadDetails();
                },
              ),
            ],
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          Row(
            children: [
              Expanded(
                child: ChTextField(
                  controller: _noteCtrl,
                  hintText: 'Add admin-only internal note...',
                ),
              ),
              const SizedBox(width: ChSpacing.gutterSm),
              ChButton(
                label: 'Add Note',
                variant: ChButtonVariant.outlined,
                onPressed: () async {
                  if (_noteCtrl.text.trim().isEmpty) return;
                  await repo.addInternalNote(widget.ticket.id, _noteCtrl.text);
                  _noteCtrl.clear();
                  await _loadDetails();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
