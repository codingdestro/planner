import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.supporting,
    this.icon,
    this.iconColor,
    this.semanticsLabel,
  });

  final String label;
  final String value;
  final String? supporting;
  final IconData? icon;
  final Color? iconColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Semantics(
      label: semanticsLabel ?? '$label, $value${supporting == null ? '' : ', $supporting'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        decoration: BoxDecoration(
          color: palette.canvas,
          borderRadius: BorderRadius.circular(AppDimens.rXl),
          border: Border.all(color: palette.hairlineSoft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label.toUpperCase(),
                    style: AppType.captionBold(palette.steel),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (icon != null)
                  Icon(icon, size: 18, color: iconColor ?? palette.steel),
              ],
            ),
            const SizedBox(height: AppDimens.xs),
            Text(
              value,
              style: AppType.statValue(palette.inkDeep),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (supporting != null) ...[
              const SizedBox(height: AppDimens.xxs),
              Text(
                supporting!,
                style: AppType.caption(palette.steel),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
