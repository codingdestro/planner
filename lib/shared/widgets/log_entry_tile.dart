import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';
import '../../features/tags/domain/tag.dart';
import 'tag_chip.dart';

class LogEntryTile extends StatelessWidget {
  const LogEntryTile({
    super.key,
    required this.title,
    required this.timeLabel,
    this.tag,
    this.notes,
    this.onDelete,
  });

  final String title;
  final String timeLabel;
  final Tag? tag;
  final String? notes;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final caption = AppType.bodySmall(palette.steel).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Dismissible(
      key: ValueKey('$title-$timeLabel'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.base),
        decoration: BoxDecoration(
          color: palette.critical,
          borderRadius: BorderRadius.circular(AppDimens.rXl),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: palette.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, size: 16, color: palette.success),
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.taskTitle(palette.inkDeep),
                  ),
                  const SizedBox(height: AppDimens.xxs),
                  Wrap(
                    spacing: AppDimens.xs,
                    runSpacing: AppDimens.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(timeLabel, style: caption),
                      if (tag != null)
                        TagChip(
                          label: tag!.title,
                          color: Color(tag!.colorValue),
                        ),
                    ],
                  ),
                  if (notes != null && notes!.isNotEmpty) ...[
                    const SizedBox(height: AppDimens.xxs),
                    Text(
                      notes!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.caption(palette.steel),
                    ),
                  ],
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: 'Delete entry',
                onPressed: onDelete,
                icon: Icon(Icons.more_vert, color: palette.steel),
              ),
          ],
        ),
      ),
    );
  }
}
