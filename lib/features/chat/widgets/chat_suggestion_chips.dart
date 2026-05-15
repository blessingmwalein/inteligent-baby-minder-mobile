import 'package:flutter/material.dart';

import '../../../core/theme/color_schemes.dart';
import '../../../core/theme/spacing.dart';

const List<String> kStarterPrompts = [
  "My baby won't stop crying",
  'Rash on her cheek',
  'Refusing to eat',
  'Coughing all night',
  'Slight fever',
];

class ChatSuggestionChips extends StatelessWidget {
  const ChatSuggestionChips({super.key, required this.onTap});
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: kStarterPrompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final prompt = kStarterPrompts[index];
          return ActionChip(
            label: Text(prompt),
            onPressed: () => onTap(prompt),
            backgroundColor: semantic.surfaceMuted,
            side: BorderSide(color: scheme.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
            ),
          );
        },
      ),
    );
  }
}
