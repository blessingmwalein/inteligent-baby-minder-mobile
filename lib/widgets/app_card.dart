import 'package:flutter/material.dart';

import '../core/theme/color_schemes.dart';
import '../core/theme/spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.outlined = true,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool outlined;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final scheme = Theme.of(context).colorScheme;

    final inner = Padding(padding: padding, child: child);

    return Material(
      color: semantic.surfaceElevated,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      elevation: elevated ? 2 : 0,
      shadowColor: scheme.shadow,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: outlined
            ? Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: scheme.outlineVariant, width: 1),
                ),
                child: inner,
              )
            : inner,
      ),
    );
  }
}
