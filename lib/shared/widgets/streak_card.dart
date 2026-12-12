import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_type.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.current,
    required this.best,
    required this.week,
    this.weekLabel = 'This week',
  });

  final int current;
  final int best;
  final List<bool> week;
  final String weekLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Semantics(
      label:
          '$current day streak. Best streak $best days. $weekLabel, '
          '${week.where((done) => done).length} of ${week.length} days completed',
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
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURRENT STREAK',
                        style: AppType.captionBold(palette.steel),
                      ),
                      const SizedBox(height: AppDimens.xxs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$current',
                            style: AppType.display(
                              size: 40,
                              weight: 500,
                              height: 1.1,
                              color: palette.inkDeep,
                            ),
                          ),
                          const SizedBox(width: AppDimens.xs),
                          Text('Days', style: AppType.bodySmall(palette.steel)),
                        ],
                      ),
                      const SizedBox(height: AppDimens.xxs),
                      Text(
                        'Best streak: $best days',
                        style: AppType.caption(palette.steel),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.streakActive.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.local_fire_department,
                    color: palette.attention,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.base),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < week.length; i++)
                  _WeekDot(
                    letter: _weekdayLetter(i),
                    done: week[i],
                    palette: palette,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _weekdayLetter(int index) =>
      const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index % 7];
}

class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.letter,
    required this.done,
    required this.palette,
  });

  final String letter;
  final bool done;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(letter, style: AppType.caption(palette.steel)),
      const SizedBox(height: AppDimens.xxs),
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: done ? palette.success : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: done ? palette.success : palette.hairlineSoft,
          ),
        ),
        child: done
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : null,
      ),
    ],
  );
}
