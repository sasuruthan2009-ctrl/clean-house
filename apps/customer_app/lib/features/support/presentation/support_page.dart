import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/ch_floating_bottom_nav.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _codeController = TextEditingController(text: 'CH-4829');

  static const _faqs = <(String q, String a)>[
    (
      'Do I need an account to book?',
      'No. Clean House supports privacy-first guest checkout without mandatory registration.',
    ),
    (
      'Which cleaning services are available?',
      'Regular Home, Deep Cleaning, Kitchen, Bathroom, Sofa & Upholstery, Carpet & Rug, and Window Cleaning.',
    ),
    (
      'Are my address or card details saved?',
      'No. Visit addresses are used for the active booking only, and card credentials/CVV are never stored.',
    ),
  ];

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
                    hintText: 'e.g. CH-4829',
                    prefixIcon: const Icon(Icons.confirmation_number_outlined),
                  ),
                  const SizedBox(height: ChSpacing.gutterMd),
                  ChButton(
                    label: 'Track Visit',
                    expanded: true,
                    onPressed: () {
                      final code = _codeController.text.trim();
                      context.push(
                        AppRoutes.trackingPath(code.isEmpty ? 'CH-4829' : code),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChSpacing.section),
            Text(
              'Frequently Asked Questions',
              style: ChTypography.titleMedium(color: scheme.onSurface),
            ),
            const SizedBox(height: ChSpacing.gutterMd),
            for (final faq in _faqs) ...[
              ChCard(
                padding: EdgeInsets.zero,
                child: Material(
                  color: Colors.transparent,
                  child: ExpansionTile(
                  title: Text(
                    faq.$1,
                    style: ChTypography.titleSmall(color: scheme.onSurface),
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
                        faq.$2,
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
                    onPressed: () => context.go(AppRoutes.inbox),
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
