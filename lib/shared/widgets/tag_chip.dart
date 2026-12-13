import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.color,
    this.selected = false,
    this.onTap,
    this.onRemove,
    this.dense = false,
  });

  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tint = color ?? palette.primary;
    final background = selected ? tint : tint.withValues(alpha: 0.12);
    final foreground = selected ? palette.canvas : tint;

    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? AppDimens.xs : AppDimens.sm,
        vertical: AppDimens.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppType.captionBold(foreground)),
          if (onRemove != null) ...[
            const SizedBox(width: AppDimens.xxs),
            Semantics(
              button: true,
              label: 'Remove $label tag',
              child: InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: Icon(Icons.close, size: 14, color: foreground),
              ),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      label: label,
      selected: selected,
      child: onTap == null
          ? chip
          : InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: chip,
            ),
    );
  }
}
