import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/color_schemes.dart';
import '../../../core/theme/spacing.dart';
import '../../../widgets/app_avatar.dart';
import '../../../widgets/triage_chip.dart';
import '../chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.showTimestamp = false,
  });

  final ChatMessage message;
  final VoidCallback? onRetry;
  final bool showTimestamp;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final semantic = context.semantic;
    final scheme = Theme.of(context).colorScheme;

    final bubbleColor = isUser ? semantic.bubbleUser : semantic.bubbleAssistant;
    final textColor   = isUser ? semantic.onBubbleUser : semantic.onBubbleAssistant;

    final bubbleRadius = BorderRadius.only(
      topLeft: Radius.circular(isUser ? AppRadii.bubble : 8),
      topRight: Radius.circular(isUser ? 8 : AppRadii.bubble),
      bottomLeft: const Radius.circular(AppRadii.bubble),
      bottomRight: const Radius.circular(AppRadii.bubble),
    );

    final hasTriageBadge = !isUser &&
        message.status == MessageStatus.sent &&
        message.triageLevel != null &&
        message.triageLevel!.toUpperCase() != 'NORMAL';

    final bubble = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg, vertical: AppSpacing.md,
      ),
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: bubbleRadius,
        border: isUser
            ? null
            : Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTriageBadge) ...[
            TriageChip(level: message.triageLevel!),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (isUser) ...[
            if (message.imageBytes != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: Image.memory(
                  message.imageBytes!,
                  width: 220,
                  fit: BoxFit.cover,
                ),
              ),
              if (message.text.isNotEmpty) const SizedBox(height: AppSpacing.sm),
            ],
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: TextStyle(color: textColor, fontSize: 15, height: 1.4),
              ),
          ] else
            MarkdownBody(
              data: message.text.isEmpty ? '…' : message.text,
              styleSheet: MarkdownStyleSheet(
                p: TextStyle(color: textColor, fontSize: 15, height: 1.5),
                strong: TextStyle(color: textColor, fontWeight: FontWeight.w700),
                listBullet: TextStyle(color: textColor, fontSize: 15),
                blockquoteDecoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
              ),
              softLineBreak: true,
            ),
          if (message.degraded && !isUser) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Working in reduced-quality mode. Try again in a moment.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: textColor.withValues(alpha: 0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (showTimestamp)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                DateFormat('h:mm a').format(message.createdAt),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: textColor.withValues(alpha: 0.6),
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ),
    );

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isUser) ...[
          const AppAvatar(kind: AppAvatarKind.assistant, size: AppAvatarSize.sm),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(child: bubble),
        if (isUser) ...[
          const SizedBox(width: AppSpacing.sm),
          _UserStatus(message: message, onRetry: onRetry),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: row,
    ).animate().fadeIn(duration: 220.ms).slideY(
          begin: 0.06, end: 0, duration: 220.ms, curve: Curves.easeOutCubic,
        );
  }
}

class _UserStatus extends StatelessWidget {
  const _UserStatus({required this.message, required this.onRetry});
  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    switch (message.status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 14, height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.6,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        );
      case MessageStatus.error:
        return GestureDetector(
          onTap: onRetry,
          child: Icon(
            Icons.refresh_rounded,
            size: 18,
            color: Theme.of(context).colorScheme.error,
          ),
        );
      case MessageStatus.sent:
        return Icon(
          Icons.check_rounded,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    }
  }
}
