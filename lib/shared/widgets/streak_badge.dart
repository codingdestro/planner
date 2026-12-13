import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class StreakBadge extends StatelessWidget {
  const StreakBadge({super.key, required this.streak, this.compact = false});

  final int streak;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final active = streak > 0;
    final iconColor = active ? palette.attention : palette.disabled;

    return Semantics(
      label: '$streak day streak',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppDimens.xs : AppDimens.md,
          vertical: AppDimens.xxs,
        ),
        decoration: BoxDecoration(
          color: active
              ? palette.streakActive.withValues(alpha: 0.18)
              : palette.surfaceSoft,
          borderRadius: BorderRadius.circular(AppDimens.rFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              size: compact ? 16 : 18,
              color: iconColor,
            ),
            const SizedBox(width: AppDimens.xxs),
            Text(
              '$streak',
              style: AppType.captionBold(
                active ? palette.inkDeep : palette.steel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
