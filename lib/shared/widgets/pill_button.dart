import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

enum PillButtonVariant { primary, ghost, tab, brand }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PillButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.selected = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final bool selected;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final child = busy
        ? SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == PillButtonVariant.primary
                  ? palette.canvas
                  : palette.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: AppDimens.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final button = switch (variant) {
      PillButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        child: child,
      ),
      PillButtonVariant.brand => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: palette.inkButton,
          foregroundColor: palette.onInkButton,
        ),
        child: child,
      ),
      PillButtonVariant.ghost => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      PillButtonVariant.tab => _TabPill(
        label: label,
        icon: icon,
        selected: selected,
        onPressed: onPressed,
      ),
    };

    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, height: AppDimens.buttonHeight, child: button);
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    this.icon,
    this.onPressed,
  });

  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final foreground = selected ? palette.canvas : palette.ink;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.inkDeep : palette.canvas,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? Colors.transparent : palette.hairline),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.base,
              vertical: AppDimens.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: foreground),
                  const SizedBox(width: AppDimens.xxs),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.captionBold(foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
