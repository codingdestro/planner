import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/streak_card.dart';
import '../../log/application/log_provider.dart';
import '../../log/application/streak_provider.dart';
import '../../log/domain/log_entry.dart';
import '../application/stats_provider.dart';
import '../domain/stats.dart';
import '../domain/stats_calculator.dart';
import '../domain/stats_range.dart';

const double _chartHeight = 180;

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  StatsRange _range = StatsRange.week;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final statsAsync = ref.watch(statsProvider(_range));
    final streak = ref.watch(streakProvider).value;
    final logs = ref.watch(logProvider).value ?? const <LogEntry>[];

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StatsHeader(
              range: _range,
              onRangeChanged: (range) => setState(() => _range = range),
            ),
            Expanded(
              child: statsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text(
                    '$error',
                    style: AppType.bodySmall(palette.steel),
                  ),
                ),
                data: (stats) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.screenPadding,
                    0,
                    AppDimens.screenPadding,
                    AppDimens.xxl,
                  ),
                  children: [
                    StreakCard(
                      current: streak?.currentStreak ?? 0,
                      best: streak?.longestStreak ?? 0,
                      week: _weekActivity(logs),
                      weekLabel: 'This week',
                    ),
                    const SizedBox(height: AppDimens.sectionGap),
                    _MetricGrid(stats: stats),
                    const SizedBox(height: AppDimens.sectionGap),
                    _ActivityCard(stats: stats, range: _range),
                    const SizedBox(height: AppDimens.sectionGap),
                    _TagSection(tags: stats.byTag),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<bool> _weekActivity(List<LogEntry> logs) {
    final weekStart = AppDateUtils.startOfWeek(DateTime.now());
    final activeDays = {
      for (final log in logs) AppDateUtils.startOfDay(log.completedAt),
    };
    return [
      for (var index = 0; index < 7; index++)
        activeDays.contains(AppDateUtils.addDays(weekStart, index)),
    ];
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({required this.range, required this.onRangeChanged});

  final StatsRange range;
  final ValueChanged<StatsRange> onRangeChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final subtitle = AppType.screenSubtitle(palette.steel)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.lg,
        AppDimens.screenPadding,
        AppDimens.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stats', style: AppType.screenTitle(palette.inkDeep)),
          const SizedBox(height: AppDimens.xxs),
          Text(
            'Today ${DateFormat('MMM d').format(DateTime.now())}',
            style: subtitle,
          ),
          const SizedBox(height: AppDimens.md),
          Wrap(
            spacing: AppDimens.xs,
            runSpacing: AppDimens.xs,
            children: [
              PillButton(
                label: 'Week',
                variant: PillButtonVariant.tab,
                selected: range == StatsRange.week,
                onPressed: () => onRangeChanged(StatsRange.week),
              ),
              PillButton(
                label: 'Month',
                variant: PillButtonVariant.tab,
                selected: range == StatsRange.month,
                onPressed: () => onRangeChanged(StatsRange.month),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.stats});

  final StatsAggregate stats;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  child: StatCard(
                    label: 'Due Today',
                    value: '${stats.dueToday}',
                    supporting:
                        '${stats.doneToday} of ${stats.dueTodayTotal} done today',
                    icon: Icons.schedule,
                    iconColor: palette.attention,
                    semanticsLabel: _dueTodaySemantics,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Semantics(
                  container: true,
                  child: StatCard(
                    label: 'Completed',
                    value: '${stats.totalCompletions}',
                    supporting: _completedSupporting,
                    icon: Icons.check_circle,
                    iconColor: palette.primary,
                    semanticsLabel: _completedSemantics,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  container: true,
                  child: StatCard(
                    label: 'Upcoming Due',
                    value: '${stats.upcomingDue}',
                    supporting: _upcomingSupporting,
                    icon: Icons.event,
                    iconColor: palette.primary,
                    semanticsLabel: _upcomingSemantics,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Semantics(
                  container: true,
                  child: StatCard(
                    label: 'On-Time Rate',
                    value: _onTimeValue,
                    supporting: 'Last ${StatsCalculator.onTimeWindowDays} days',
                    icon: Icons.trending_up,
                    iconColor: palette.success,
                    semanticsLabel: _onTimeSemantics,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String get _dueTodaySemantics =>
      'Due today: ${_taskCount(stats.dueToday)} left, with '
      '${stats.doneToday} of ${stats.dueTodayTotal} already done.';

  String get _completedSupporting {
    final delta = stats.weekDelta;
    if (delta > 0) {
      return '+$delta vs last week';
    }
    if (delta < 0) {
      return '$delta vs last week';
    }
    return 'No change vs last week';
  }

  String get _completedSemantics {
    final delta = stats.weekDelta;
    final comparison = delta > 0
        ? '$delta more than last week'
        : delta < 0
        ? '${-delta} fewer than last week'
        : 'the same as last week';
    return 'Completed: ${_taskCount(stats.totalCompletions)}, $comparison.';
  }

  String get _upcomingSupporting {
    final start = stats.upcomingRangeStart;
    final end = stats.upcomingRangeEnd;
    if (stats.upcomingDue == 0 || start == null || end == null) {
      return 'Nothing scheduled';
    }
    final format = DateFormat('MMM d');
    if (AppDateUtils.isSameDay(start, end)) {
      return format.format(start);
    }
    return '${format.format(start)} – ${format.format(end)}';
  }

  String get _upcomingSemantics {
    final start = stats.upcomingRangeStart;
    final end = stats.upcomingRangeEnd;
    if (stats.upcomingDue == 0 || start == null || end == null) {
      return 'Upcoming due: no tasks are scheduled after today.';
    }
    final format = DateFormat('MMM d');
    final tasks = _taskCount(stats.upcomingDue);
    if (AppDateUtils.isSameDay(start, end)) {
      return 'Upcoming due: $tasks on ${format.format(start)}.';
    }
    return 'Upcoming due: $tasks between ${format.format(start)} and '
        '${format.format(end)}.';
  }

  String _taskCount(int count) => count == 1 ? '1 task' : '$count tasks';

  String get _onTimeValue {
    final rate = stats.onTimeRate;
    return rate == null ? '—' : '${(rate * 100).round()}%';
  }

  String get _onTimeSemantics {
    final rate = stats.onTimeRate;
    final window = StatsCalculator.onTimeWindowDays;
    if (rate == null) {
      return 'On-time rate: no completed tasks had a due date in the last '
          '$window days.';
    }
    return 'On-time rate: ${(rate * 100).round()} percent over the last '
        '$window days.';
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.stats, required this.range});

  final StatsAggregate stats;
  final StatsRange range;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final total = stats.rangeCompletions;
    final title = range == StatsRange.week ? 'This Week' : 'This Month';

    return Container(
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(AppDimens.rXl),
        border: Border.all(color: palette.hairlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: '$title · $total tasks',
            excludeSemantics: true,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppType.sectionHeader(palette.inkDeep),
                  ),
                ),
                _CountPill(label: '$total tasks'),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.base),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
              child: AppEmptyState(
                icon: Icons.bar_chart,
                headline: 'No completions',
                message: range == StatsRange.week
                    ? 'Finish a task this week to fill the chart.'
                    : 'Finish a task this month to fill the chart.',
              ),
            )
          else
            SizedBox(
              height: _chartHeight,
              child: _RangeBarChart(days: stats.dailyActivity, range: range),
            ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.xxs,
      ),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppDimens.rFull),
      ),
      child: Text(
        label,
        style: AppType.captionBold(palette.primaryDeep)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

class _RangeBarChart extends StatelessWidget {
  const _RangeBarChart({required this.days, required this.range});

  final List<DailyActivity> days;
  final StatsRange range;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final labelStyle = AppType.caption(palette.steel)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final maxCount = days.fold<int>(
      0,
      (max, day) => day.completions > max ? day.completions : max,
    );
    final compact = days.length > 14;

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth / days.length * 0.55)
            .clamp(AppDimens.rSm, AppDimens.lg)
            .toDouble();

        return Semantics(
          container: true,
          label: _chartSemantics(),
          excludeSemantics: true,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: (maxCount + 1).toDouble(),
              alignment: BarChartAlignment.spaceAround,
              barGroups: [
                for (var index = 0; index < days.length; index++)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: days[index].completions.toDouble(),
                        color: palette.chartBar,
                        width: barWidth,
                        borderRadius: BorderRadius.circular(AppDimens.rFull),
                        label: BarChartRodLabel(
                          show: !compact,
                          text: '${days[index].completions}',
                          style: labelStyle,
                        ),
                      ),
                    ],
                  ),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: AppDimens.xl,
                    interval: compact ? 5 : 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.round();
                      if (index < 0 || index >= days.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: AppDimens.xxs,
                        child: Text(
                          _axisLabel(days[index].date),
                          style: labelStyle,
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => palette.inkButton,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                        '${rod.toY.toInt()}',
                        AppType.captionBold(palette.onInkButton),
                      ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _axisLabel(DateTime date) => range == StatsRange.week
      ? DateFormat('E').format(date).substring(0, 1)
      : '${date.day}';

  String _chartSemantics() {
    final entries = [
      for (final day in days)
        '${DateFormat('EEE').format(day.date)} ${day.completions}',
    ];
    return 'Daily completions, ${entries.join(', ')}.';
  }
}

class _TagSection extends StatelessWidget {
  const _TagSection({required this.tags});

  final List<StatsTagCount> tags;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final visible = tags.take(4).toList();
    final maxCount = visible.isEmpty ? 0 : visible.first.count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Completed by Tag'),
        if (visible.isEmpty)
          AppEmptyState(
            icon: Icons.sell_outlined,
            headline: 'No tagged completions',
            message: 'Tag a task to see where your work goes.',
          )
        else
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: palette.canvas,
              borderRadius: BorderRadius.circular(AppDimens.rXl),
              border: Border.all(color: palette.hairlineSoft),
            ),
            child: Column(
              children: [
                for (var index = 0; index < visible.length; index++) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: palette.hairlineSoft,
                    ),
                  _TagRow(tag: visible[index], maxCount: maxCount),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.tag, required this.maxCount});

  final StatsTagCount tag;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final fraction = maxCount == 0 ? 0.0 : tag.count / maxCount;

    return Semantics(
      label: '${tag.label}: ${_countLabel(tag.count)} completed',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.cardPadding,
          vertical: AppDimens.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tag.label,
                    style: AppType.buttonLabel(palette.inkDeep),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppDimens.xs),
                Text(
                  _countLabel(tag.count),
                  style: AppType.bodySmall(palette.steel).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.rFull),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: AppDimens.xs,
                color: palette.chartBar,
                backgroundColor: palette.chartTrack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _countLabel(int count) => count == 1 ? '1 task' : '$count tasks';
}
