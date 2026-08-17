import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.title,
    required this.isCompleted,
    required this.isOverdue,
    this.notes,
    this.dueLabel,
    this.onComplete,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final String title;
  final bool isCompleted;
  final bool isOverdue;
  final String? notes;
  final String? dueLabel;
  final VoidCallback? onComplete;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(title),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        child: ListTile(
          minVerticalPadding: 12,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: 4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.cardRadius),
          ),
          leading: _CompletionCheckbox(
            isCompleted: isCompleted,
            onComplete: onComplete,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              color: isCompleted
                  ? colorScheme.onSurface.withValues(alpha: 0.45)
                  : colorScheme.onSurface,
            ),
          ),
          subtitle: _buildSubtitle(context),
          trailing: PopupMenuButton<String>(
            tooltip: 'Task actions',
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
          onTap: onTap,
        ),
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context) {
    final parts = <String>[
      if (isOverdue) 'Overdue',
      ?dueLabel,
      ?notes,
    ];

    if (parts.isEmpty) {
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          parts.join(' · '),
          style: TextStyle(
            fontSize: 14,
            color: isOverdue
                ? AppPalette.of(context).overdue
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _CompletionCheckbox extends StatelessWidget {
  const _CompletionCheckbox({
    required this.isCompleted,
    required this.onComplete,
  });

  final bool isCompleted;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final success = AppPalette.of(context).success;

    return Tooltip(
      message: isCompleted ? 'Mark as incomplete' : 'Mark as complete',
      child: Semantics(
        button: true,
        checked: isCompleted,
        label: isCompleted ? 'Mark as incomplete' : 'Mark as complete',
        child: InkWell(
          onTap: onComplete,
          customBorder: const CircleBorder(),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isCompleted ? success : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isCompleted ? success : colorScheme.outline,
                width: 2,
              ),
            ),
            child: isCompleted
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        ),
      ),
    );
  }
}
