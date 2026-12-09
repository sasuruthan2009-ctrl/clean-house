import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/chat_models.dart';
import '../domain/chat_provider.dart';

class ChatbotPage extends ConsumerStatefulWidget {
  const ChatbotPage({super.key});

  @override
  ConsumerState<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends ConsumerState<ChatbotPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSend([String? overrideText]) {
    final text = overrideText ?? _inputController.text;
    if (overrideText == null) {
      _inputController.clear();
    }
    ref.read(chatControllerProvider.notifier).sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: ChMotion.surfaceEnter,
          curve: ChMotion.surfaceEnterCurve,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chatState = ref.watch(chatControllerProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: const Text('Clean House Assistant'),
        actions: [
          IconButton(
            tooltip: 'Clear conversation',
            icon: const Icon(Icons.delete_outline),
            onPressed: () =>
                ref.read(chatControllerProvider.notifier).clearConversation(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                ChSpacing.pageMargin,
                ChSpacing.gutterMd,
                ChSpacing.pageMargin,
                ChSpacing.gutterLg,
              ),
              itemCount:
                  chatState.messages.length + (chatState.isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatState.messages.length) {
                  return const _TypingIndicatorBubble();
                }
                final msg = chatState.messages[index];
                return _MessageBubble(message: msg);
              },
            ),
          ),
          if (chatState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.pageMargin,
                vertical: ChSpacing.gutterSm,
              ),
              child: ChCard(
                backgroundColor: scheme.errorContainer,
                padding: const EdgeInsets.symmetric(
                  horizontal: ChSpacing.gutterMd,
                  vertical: ChSpacing.gutterSm,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 18,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: ChSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        chatState.errorMessage!,
                        style: ChTypography.bodySmall(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                    if (chatState.lastFailedPrompt != null)
                      TextButton(
                        onPressed: () => ref
                            .read(chatControllerProvider.notifier)
                            .retryLastMessage(),
                        child: const Text('Retry'),
                      ),
                  ],
                ),
              ),
            ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: ChSpacing.pageMargin,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: kSuggestedChatPrompts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: ChSpacing.gutterSm),
              itemBuilder: (context, index) {
                final prompt = kSuggestedChatPrompts[index];
                return ActionChip(
                  label: Text(
                    prompt,
                    style: ChTypography.labelMedium(color: scheme.onSurface),
                  ),
                  backgroundColor: scheme.surfaceContainerLow,
                  side: BorderSide(color: scheme.outlineVariant),
                  onPressed:
                      chatState.isLoading ? null : () => _handleSend(prompt),
                );
              },
            ),
          ),
          const SizedBox(height: ChSpacing.gutterSm),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                ChSpacing.pageMargin,
                ChSpacing.gutterSm,
                ChSpacing.pageMargin,
                ChSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _handleSend(),
                      decoration: const InputDecoration(
                        hintText: 'Ask about services, booking, or tracking...',
                      ),
                    ),
                  ),
                  const SizedBox(width: ChSpacing.gutterSm),
                  IconButton.filled(
                    tooltip: 'Send',
                    onPressed: chatState.isLoading ? null : () => _handleSend(),
                    style: IconButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.send_rounded),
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

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.role == ChatRole.user;
    final timeStr =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:'
        '${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: ChSpacing.gutterMd),
          padding: const EdgeInsets.symmetric(
            horizontal: ChSpacing.gutterLg,
            vertical: ChSpacing.gutterMd,
          ),
          decoration: BoxDecoration(
            color: isUser ? scheme.primary : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(ChRadius.md),
              topRight: const Radius.circular(ChRadius.md),
              bottomLeft: Radius.circular(isUser ? ChRadius.md : ChRadius.sm),
              bottomRight: Radius.circular(isUser ? ChRadius.sm : ChRadius.md),
            ),
            border: isUser ? null : Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.content,
                style: ChTypography.bodyMedium(
                  color: isUser ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
              const SizedBox(height: ChSpacing.gutterXs),
              Text(
                timeStr,
                style: ChTypography.labelSmall(
                  color: isUser
                      ? scheme.onPrimary.withValues(alpha: 0.7)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: ChSpacing.gutterMd),
        padding: const EdgeInsets.symmetric(
          horizontal: ChSpacing.gutterLg,
          vertical: ChSpacing.gutterMd,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: ChRadius.mdAll,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: ChSpacing.gutterSm),
            Text(
              'Clean House Assistant is typing...',
              style: ChTypography.bodySmall(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
