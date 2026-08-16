import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';

enum StatsRange { week, month }

class _DailyActivity {
  const _DailyActivity(this.date, this.completions);

  final DateTime date;
  final int completions;
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsRange _range = StatsRange.week;

  late final List<_DailyActivity> _weekData = _buildWeekData();
  late final List<_DailyActivity> _monthData = _buildMonthData();

  @override
  Widget build(BuildContext context) {
    final data = _range == StatsRange.week ? _weekData : _monthData;
    final totalCompletions = data.fold<int>(0, (sum, day) => sum + day.completions);
    final averagePerDay = data.isEmpty ? 0.0 : totalCompletions / data.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stats'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimens.sm),
            child: SegmentedButton<StatsRange>(
              segments: const [
                ButtonSegment(value: StatsRange.week, label: Text('Week')),
                ButtonSegment(value: StatsRange.month, label: Text('Month')),
              ],
              selected: {_range},
              onSelectionChanged: (selection) =>
                  setState(() => _range = selection.first),
              showSelectedIcon: false,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        children: [
          _HeroStreakCard(
            currentStreak: 5,
            longestStreak: 12,
          ),
          const SizedBox(height: AppDimens.sectionGap),
          _SummaryGrid(
            totalCompletions: totalCompletions,
            completionRate: 0.72,
            averagePerDay: averagePerDay,
            mostProductiveDay: _mostProductiveDay(data),
          ),
          const SizedBox(height: AppDimens.sectionGap),
          _ActivityChart(
            data: data,
            range: _range,
          ),
        ],
      ),
    );
  }

  List<_DailyActivity> _buildWeekData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const values = [2, 3, 1, 4, 0, 2, 3];

    return List.generate(7, (index) {
      final dayOffset = 6 - index;
      return _DailyActivity(
        today.subtract(Duration(days: dayOffset)),
        values[index],
      );
    });
  }

  List<_DailyActivity> _buildMonthData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(30, (index) {
      final dayOffset = 29 - index;
      final value = (index * 7 + 3) % 5;
      return _DailyActivity(
        today.subtract(Duration(days: dayOffset)),
        index % 9 == 0 ? 0 : value,
      );
    });
  }

  String _mostProductiveDay(List<_DailyActivity> data) {
    if (data.every((day) => day.completions == 0)) {
      return '—';
    }

    final best = data.reduce(
      (a, b) => b.completions > a.completions ? b : a,
    );
    return DateFormat('EEE').format(best.date);
  }
}

class _HeroStreakCard extends StatelessWidget {
  const _HeroStreakCard({
    required this.currentStreak,
    required this.longestStreak,
  });

  final int currentStreak;
  final int longestStreak;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Container(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimens.cardRadius),
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withValues(alpha: 0.9),
              AppColors.streakActive,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: 56,
              color: Colors.white.withValues(alpha: 0.95),
            ),
            const SizedBox(width: AppDimens.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$currentStreak day streak',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Longest: $longestStreak days',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.totalCompletions,
    required this.completionRate,
    required this.averagePerDay,
    required this.mostProductiveDay,
  });

  final int totalCompletions;
  final double completionRate;
  final double averagePerDay;
  final String mostProductiveDay;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppDimens.sm,
      crossAxisSpacing: AppDimens.sm,
      childAspectRatio: 1.6,
      children: [
        _StatCard(
          label: 'Completed',
          value: '$totalCompletions',
          icon: Icons.check_circle_outline,
        ),
        _StatCard(
          label: 'Completion rate',
          value: '${(completionRate * 100).round()}%',
          icon: Icons.track_changes,
        ),
        _StatCard(
          label: 'Avg / day',
          value: averagePerDay.toStringAsFixed(1),
          icon: Icons.trending_up,
        ),
        _StatCard(
          label: 'Best day',
          value: mostProductiveDay,
          icon: Icons.emoji_events_outlined,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: AppDimens.xs),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({
    required this.data,
    required this.range,
  });

  final List<_DailyActivity> data;
  final StatsRange range;

  @override
  Widget build(BuildContext context) {
    final hasData = data.any((day) => day.completions > 0);

    if (!hasData) {
      return const _EmptyChart();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.md,
          AppDimens.lg,
          AppDimens.md,
          AppDimens.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              range == StatsRange.week
                  ? 'Daily activity (7 days)'
                  : 'Daily activity (30 days)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppDimens.lg),
            SizedBox(
              height: 220,
              child: range == StatsRange.week
                  ? _buildBarChart(context)
                  : _buildLineChart(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxY = data.fold<int>(0, (max, day) => day.completions > max ? day.completions : max);
    final chartMaxY = (maxY + 1).clamp(3, 10).toDouble();

    return BarChart(
      BarChartData(
        maxY: chartMaxY,
        barGroups: List.generate(data.length, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data[index].completions.toDouble(),
                color: colorScheme.primary,
                width: 18,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          );
        }),
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                if (value == value.roundToDouble()) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    DateFormat('E').format(data[index].date),
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colorScheme.outline.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colorScheme.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()}',
                TextStyle(
                  color: colorScheme.onInverseSurface,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLineChart(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxY = data.fold<int>(0, (max, day) => day.completions > max ? day.completions : max);
    final chartMaxY = (maxY + 1).clamp(3, 10).toDouble();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: chartMaxY,
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(data.length, (index) {
              return FlSpot(index.toDouble(), data[index].completions.toDouble());
            }),
            isCurved: true,
            curveSmoothness: 0.3,
            preventCurveOverShooting: true,
            color: colorScheme.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: colorScheme.primary.withValues(alpha: 0.1),
            ),
          ),
        ],
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                if (value == value.roundToDouble()) {
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 5,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    DateFormat('MMM d').format(data[index].date),
                    style: TextStyle(
                      fontSize: 10,
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colorScheme.outline.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colorScheme.inverseSurface,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '${spot.y.toInt()}',
                  TextStyle(
                    color: colorScheme.onInverseSurface,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Column(
          children: [
            Icon(Icons.insert_chart_outlined, size: 48, color: colorScheme.primary),
            const SizedBox(height: AppDimens.md),
            Text(
              'No activity in this range',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              'Complete a task to see your progress.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
