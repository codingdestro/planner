import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';
import '../../features/tags/domain/tag.dart';
import 'tag_chip.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.keyId,
    required this.title,
    required this.isCompleted,
    required this.isOverdue,
    this.timeLabel,
    this.tag,
    this.onComplete,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Object keyId;
  final String title;
  final bool isCompleted;
  final bool isOverdue;
  final String? timeLabel;
  final Tag? tag;
  final VoidCallback? onComplete;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Dismissible(
      key: ValueKey(keyId),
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
      child: Material(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(AppDimens.rXl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.rXl),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.cardPadding,
              vertical: AppDimens.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CompletionBox(
                  isCompleted: isCompleted,
                  onComplete: onComplete,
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
                        style: AppType.taskTitle(
                          isCompleted ? palette.disabled : palette.inkDeep,
                        ).copyWith(
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: palette.disabled,
                        ),
                      ),
                      if (timeLabel != null || tag != null) ...[
                        const SizedBox(height: AppDimens.xs),
                        Wrap(
                          spacing: AppDimens.xs,
                          runSpacing: AppDimens.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (timeLabel != null)
                              Text(
                                timeLabel!,
                                style: AppType.bodySmall(
                                  isOverdue ? palette.critical : palette.steel,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            if (tag != null)
                              TagChip(
                                label: tag!.title,
                                color: Color(tag!.colorValue),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Task actions',
                  icon: Icon(Icons.more_vert, color: palette.steel),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit?.call();
                    } else if (value == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletionBox extends StatelessWidget {
  const _CompletionBox({required this.isCompleted, this.onComplete});

  final bool isCompleted;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Tooltip(
      message: isCompleted ? 'Mark as incomplete' : 'Mark as complete',
      child: Semantics(
        button: true,
        checked: isCompleted,
        label: isCompleted ? 'Mark as incomplete' : 'Mark as complete',
        child: InkWell(
          onTap: onComplete,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted ? palette.success : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? palette.success : palette.hairline,
                  width: 1.5,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
