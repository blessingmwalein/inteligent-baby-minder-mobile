import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/color_schemes.dart';
import '../../../core/theme/spacing.dart';

class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: semantic.bubbleAssistant,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(AppRadii.bubble),
            bottomLeft: Radius.circular(AppRadii.bubble),
            bottomRight: Radius.circular(AppRadii.bubble),
          ),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              margin: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: _Dot(delayMs: i * 150, color: semantic.onBubbleAssistant),
            );
          }),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.delayMs, required this.color});
  final int delayMs;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.6),
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fadeIn(duration: 400.ms, delay: delayMs.ms, curve: Curves.easeInOut)
        .scale(begin: const Offset(0.7, 0.7), end: const Offset(1.0, 1.0));
  }
}
