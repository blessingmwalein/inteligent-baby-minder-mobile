import 'package:flutter/material.dart';

import '../core/theme/color_schemes.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semantic;
    final isDark = scheme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.surface, semantic.surfaceMuted],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _SoftBlob(
              color: isDark
                  ? scheme.primaryContainer.withValues(alpha: 0.25)
                  : scheme.primaryContainer.withValues(alpha: 0.6),
              size: 220,
            ),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: _SoftBlob(
              color: isDark
                  ? scheme.secondaryContainer.withValues(alpha: 0.2)
                  : scheme.secondaryContainer.withValues(alpha: 0.5),
              size: 240,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SoftBlob extends StatelessWidget {
  const _SoftBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }
}
