import 'package:flutter/material.dart';

enum AppAvatarKind { user, assistant }
enum AppAvatarSize { sm, md, lg }

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.kind,
    this.size = AppAvatarSize.md,
    this.initials,
  });

  final AppAvatarKind kind;
  final AppAvatarSize size;
  final String? initials;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dimension = switch (size) {
      AppAvatarSize.sm => 28.0,
      AppAvatarSize.md => 40.0,
      AppAvatarSize.lg => 64.0,
    };
    final fontSize = switch (size) {
      AppAvatarSize.sm => 11.0,
      AppAvatarSize.md => 14.0,
      AppAvatarSize.lg => 22.0,
    };
    final bg = kind == AppAvatarKind.user ? scheme.primaryContainer : scheme.secondaryContainer;
    final fg = kind == AppAvatarKind.user ? scheme.onPrimaryContainer : scheme.onSecondaryContainer;
    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: kind == AppAvatarKind.assistant
          ? Icon(Icons.spa_rounded, size: dimension * 0.5, color: fg)
          : Text(
              (initials ?? '?').toUpperCase(),
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
              ),
            ),
    );
  }
}

String initialsFor(String? name, String? email) {
  if (name != null && name.trim().isNotEmpty) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, parts.first.length.clamp(0, 2));
    return '${parts.first[0]}${parts.last[0]}';
  }
  if (email != null && email.isNotEmpty) {
    return email.substring(0, email.length.clamp(0, 2));
  }
  return '?';
}
