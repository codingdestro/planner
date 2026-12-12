import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.count,
    this.trailing,
  });

  final String title;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimens.base,
        bottom: AppDimens.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: AppType.sectionHeader(palette.inkDeep)),
          ),
          if (count != null)
            Text('$count', style: AppType.captionBold(palette.steel)),
          ?trailing,
        ],
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppDimens.xs, top: AppDimens.base),
    child: Text(
      label,
      style: AppType.captionBold(AppPalette.of(context).slate),
    ),
  );
}
