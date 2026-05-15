import 'package:flutter/material.dart';

import '../core/theme/color_schemes.dart';
import '../core/theme/spacing.dart';

enum AppBannerKind { info, success, warning, danger }

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.kind = AppBannerKind.info,
    this.icon,
    this.onDismiss,
    this.action,
  });

  final String message;
  final AppBannerKind kind;
  final IconData? icon;
  final VoidCallback? onDismiss;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final color = switch (kind) {
      AppBannerKind.info    => semantic.info,
      AppBannerKind.success => semantic.success,
      AppBannerKind.warning => semantic.warning,
      AppBannerKind.danger  => semantic.danger,
    };
    final defaultIcon = switch (kind) {
      AppBannerKind.info    => Icons.info_outline,
      AppBannerKind.success => Icons.check_circle_outline,
      AppBannerKind.warning => Icons.warning_amber_rounded,
      AppBannerKind.danger  => Icons.error_outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 18, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: AppSpacing.sm),
            action!,
          ],
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: Icon(Icons.close, size: 16, color: color),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minHeight: 24, minWidth: 24),
            ),
        ],
      ),
    );
  }
}
