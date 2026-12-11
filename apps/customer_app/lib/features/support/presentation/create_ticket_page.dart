import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../domain/support_models.dart';
import '../domain/support_provider.dart';

class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends ConsumerState<CreateTicketPage> {
  final _subjectController = TextEditingController();
  final _bookingController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = kSupportTicketCategories.first;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _subjectController.dispose();
    _bookingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      final ticket = await ref.read(supportRepositoryProvider).createTicket(
            subject: _subjectController.text,
            category: _category,
            description: _descriptionController.text,
            bookingCode: _bookingController.text,
          );
      ref.invalidate(mySupportTicketsProvider);
      if (!mounted) return;
      context.pushReplacement(
        AppRoutes.supportTicketDetailPath(ticket.id),
        extra: ticket,
      );
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorText = 'Something went wrong. Please try again later.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(title: const Text('Create Support Ticket')),
      body: ListView(
        padding: ChSpacing.pagePadding,
        children: [
          Text(
            'Need human help?',
            style: ChTypography.headlineSmall(color: scheme.onSurface),
          ),
          const SizedBox(height: ChSpacing.gutterXs),
          Text(
            'Submit your issue and our support team will reply here.',
            style: ChTypography.bodyMedium(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: ChSpacing.gutterLg),
          if (_errorText != null) ...[
            ChCard(
              backgroundColor: scheme.surfaceContainerLow,
              child: Text(
                _errorText!,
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
                ChTextField(
                  controller: _subjectController,
                  label: 'Subject',
                  hintText: 'Brief summary of your issue',
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                Text(
                  'Category',
                  style: ChTypography.labelMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  items: kSupportTicketCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                ChTextField(
                  controller: _bookingController,
                  label: 'Booking Reference (Optional)',
                  hintText: 'e.g. CH-A1B2C3',
                ),
                const SizedBox(height: ChSpacing.gutterMd),
                Text(
                  'Description',
                  style: ChTypography.labelMedium(color: scheme.onSurface),
                ),
                const SizedBox(height: ChSpacing.gutterSm),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Describe what happened...',
                  ),
                ),
                const SizedBox(height: ChSpacing.gutterXl),
                ChButton(
                  label: 'Submit Ticket',
                  expanded: true,
                  isLoading: _submitting,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
