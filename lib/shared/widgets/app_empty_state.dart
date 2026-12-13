import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.headline,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String headline;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: palette.surfaceSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: palette.primary),
            ),
            const SizedBox(height: AppDimens.base),
            Text(
              headline,
              style: AppType.cardTitle(palette.inkDeep),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.xs),
            Text(
              message,
              style: AppType.bodySmall(palette.steel),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppDimens.base),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
