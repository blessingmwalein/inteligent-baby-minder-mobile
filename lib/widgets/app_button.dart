import 'package:flutter/material.dart';

import '../core/theme/motion.dart';
import '../core/theme/spacing.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }
enum AppButtonSize { sm, md, lg }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool fullWidth;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, border) = _palette(scheme);
    final padding = switch (widget.size) {
      AppButtonSize.sm => const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      AppButtonSize.md => const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      AppButtonSize.lg => const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
    };
    final fontSize = switch (widget.size) {
      AppButtonSize.sm => 13.0,
      AppButtonSize.md => 15.0,
      AppButtonSize.lg => 16.0,
    };

    final child = AnimatedScale(
      scale: _pressed && !disabled ? 0.97 : 1.0,
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      child: AnimatedOpacity(
        opacity: disabled && !widget.isLoading ? 0.5 : 1.0,
        duration: AppMotion.fast,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: border != null ? Border.all(color: border, width: 1.2) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (widget.isLoading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: fg,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.trailingIcon != null && !widget.isLoading) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(widget.trailingIcon, size: 18, color: fg),
              ],
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTap: disabled ? null : widget.onPressed,
      behavior: HitTestBehavior.opaque,
      child: widget.fullWidth ? SizedBox(width: double.infinity, child: child) : child,
    );
  }

  (Color bg, Color fg, Color? border) _palette(ColorScheme s) {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return (s.primary, s.onPrimary, null);
      case AppButtonVariant.secondary:
        return (s.secondaryContainer, s.onSecondaryContainer, null);
      case AppButtonVariant.ghost:
        return (Colors.transparent, s.primary, s.outlineVariant);
      case AppButtonVariant.danger:
        return (s.error, s.onError, null);
    }
  }
}
