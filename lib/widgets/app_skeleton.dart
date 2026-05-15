import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme/color_schemes.dart';
import '../core/theme/spacing.dart';

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: semantic.surfaceMuted,
        borderRadius: BorderRadius.circular(radius),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(
          duration: 1200.ms,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        );
  }
}

class ChatBubbleSkeleton extends StatelessWidget {
  const ChatBubbleSkeleton({super.key, this.alignment = Alignment.centerLeft});
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.md),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: context.semantic.bubbleAssistant,
          borderRadius: BorderRadius.circular(AppRadii.bubble),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSkeleton(width: 220, height: 12),
            SizedBox(height: AppSpacing.xs),
            AppSkeleton(width: 180, height: 12),
            SizedBox(height: AppSpacing.xs),
            AppSkeleton(width: 140, height: 12),
          ],
        ),
      ),
    );
  }
}
