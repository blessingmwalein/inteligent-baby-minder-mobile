import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/spacing.dart';
import '../../../widgets/app_avatar.dart';
import '../../../widgets/app_card.dart';

class ChatIntroHero extends StatelessWidget {
  const ChatIntroHero({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppAvatar(kind: AppAvatarKind.assistant, size: AppAvatarSize.lg),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hi, I'm Baby Minder.", style: t.headlineSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Your warm, evidence-aware assistant for the first three years.',
                        style: t.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              "Tell me what's going on — symptoms, behavior, sleep, feeding, anything — and I'll help you figure out what to do next.",
              style: t.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Note: I am not a doctor. For emergencies, call your local emergency number.',
              style: t.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }
}
