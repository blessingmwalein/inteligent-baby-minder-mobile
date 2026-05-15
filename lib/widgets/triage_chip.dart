import 'package:flutter/material.dart';

import '../core/theme/color_schemes.dart';
import '../core/theme/spacing.dart';

class TriageChip extends StatelessWidget {
  const TriageChip({super.key, required this.level, this.compact = false});

  final String level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final (color, icon, label) = _config(semantic, level);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? 4 : AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: color),
          SizedBox(width: compact ? 4 : AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  (Color, IconData, String) _config(AppSemanticColors s, String level) {
    switch (level.toUpperCase()) {
      case 'CONSULT_DOCTOR':
        return (s.triageConsult, Icons.medical_information_outlined, 'Consult');
      case 'URGENT':
        return (s.triageUrgent, Icons.warning_amber_rounded, 'Urgent');
      case 'EMERGENCY':
        return (s.triageEmergency, Icons.local_hospital_rounded, 'Emergency');
      case 'NORMAL':
      default:
        return (s.triageNormal, Icons.check_circle_outline, 'Normal');
    }
  }
}
