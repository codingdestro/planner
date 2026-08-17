import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';

class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.streak,
    this.compact = false,
  });

  final int streak;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final active = streak > 0;
    final color = active
        ? AppPalette.of(context).streakActive
        : Theme.of(context).colorScheme.outline;

    return Semantics(
      label: '$streak day streak',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department, size: compact ? 16 : 20, color: color),
            const SizedBox(width: 4),
            Text(
              '$streak',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: compact ? 12 : 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
