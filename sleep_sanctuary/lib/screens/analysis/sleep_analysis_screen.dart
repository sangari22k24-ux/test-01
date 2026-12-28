import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/sleep_entry.dart';
import '../../providers/diary_provider.dart';
import '../../providers/routine_provider.dart';
import '../../services/sleep_analysis_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';
import '../diary/sleep_entry_form_screen.dart';

class SleepAnalysisScreen extends StatefulWidget {
  const SleepAnalysisScreen({super.key});

  @override
  State<SleepAnalysisScreen> createState() => _SleepAnalysisScreenState();
}

class _SleepAnalysisScreenState extends State<SleepAnalysisScreen> {
  AnalysisPeriod _period = AnalysisPeriod.weekly;

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryProvider>();
    final routine = context.watch<RoutineProvider>();
    final report = diary.analyze(
      period: _period,
      targetDurationMinutes: routine.targetSleepDurationMinutes,
    );

    return StarfieldBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sleep Analysis',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Insights computed directly from your recorded Sleep Diary entries.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),

              // Weekly / Monthly period switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.nightVoid.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: AnalysisPeriod.values.map((period) {
                    final selected = _period == period;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _period = period),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.royalPurple
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${period.label} (${period.days}d)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Honest self-reported data badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepPurple.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppColors.calmTeal,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Based solely on your logged diary entries — no estimated or sensor-fabricated sleep data is shown.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (!report.hasEntries)
                EmptyStateView(
                  icon: Icons.bar_chart_rounded,
                  title: 'No data for the last ${_period.days} days',
                  message:
                      'Log at least one night in your Sleep Diary to see real duration charts, consistency scores, and personal insights.',
                  actionLabel: 'Log a Night',
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SleepEntryFormScreen(),
                      ),
                    );
                  },
                )
              else ...[
                // Summary KPI Grid
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Avg Duration',
                        value: SleepEntry.formatDuration(
                          report.averageDurationMinutes!,
                        ),
                        subtitle:
                            'Goal: ${SleepEntry.formatDuration(report.targetDurationMinutes)}',
                        icon: Icons.schedule_rounded,
                        accent: AppColors.lavender,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        label: 'Avg Quality',
                        value: '${report.averageQuality!.toStringAsFixed(1)} / 5',
                        subtitle:
                            '${report.entries.length} ${report.entries.length == 1 ? 'entry' : 'entries'} logged',
                        icon: Icons.star_rounded,
                        accent: AppColors.moonlightGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        label: 'Bedtime Consistency',
                        value: report.bedtimeConsistencyScore != null
                            ? '${report.bedtimeConsistencyScore}%'
                            : 'Need 2+',
                        subtitle: report.bedtimeStdDevMinutes != null
                            ? '±${report.bedtimeStdDevMinutes!.round()} min · avg ${SleepAnalysisService.formatMinutesFromMidnight(report.averageBedtimeMinutes!)}'
                            : 'Avg ${SleepAnalysisService.formatMinutesFromMidnight(report.averageBedtimeMinutes!)}',
                        icon: Icons.bedtime_rounded,
                        accent: AppColors.calmTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        label: 'Wake Consistency',
                        value: report.wakeConsistencyScore != null
                            ? '${report.wakeConsistencyScore}%'
                            : 'Need 2+',
                        subtitle: report.wakeStdDevMinutes != null
                            ? '±${report.wakeStdDevMinutes!.round()} min · avg ${SleepAnalysisService.formatMinutesFromMidnight(report.averageWakeMinutes!)}'
                            : 'Avg ${SleepAnalysisService.formatMinutesFromMidnight(report.averageWakeMinutes!)}',
                        icon: Icons.wb_sunny_outlined,
                        accent: AppColors.warmAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Sleep Duration Chart
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sleep Duration (Hours)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Goal ${(report.targetDurationMinutes / 60).toStringAsFixed(1)}h',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.calmTeal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 205,
                        child: _DurationBarChart(
                          entries: report.entries,
                          goalHours: report.targetDurationMinutes / 60.0,
                          isWeekly: _period == AnalysisPeriod.weekly,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Sleep Quality Trend Line Chart
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sleep Quality Trend (1–5)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 190,
                        child: _QualityLineChart(
                          entries: report.entries,
                          isWeekly: _period == AnalysisPeriod.weekly,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Plain-English Insights
                SanctuaryCard(
                  gradient: AppColors.heroCardGradient,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 19,
                            color: AppColors.moonlightGold,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Personal Insights',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...report.insights.map(
                        (insight) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.lavender,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  insight,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return SanctuaryCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationBarChart extends StatelessWidget {
  final List<SleepEntry> entries;
  final double goalHours;
  final bool isWeekly;

  const _DurationBarChart({
    required this.entries,
    required this.goalHours,
    required this.isWeekly,
  });

  @override
  Widget build(BuildContext context) {
    double maxHours = goalHours + 1.5;
    for (final e in entries) {
      final h = e.durationMinutes / 60.0;
      if (h + 1 > maxHours) maxHours = h + 1;
    }
    maxHours = maxHours.ceilToDouble().clamp(8.0, 14.0);

    final labelStep = entries.length <= 7
        ? 1
        : (entries.length / 6).ceil();

    return BarChart(
      BarChartData(
        maxY: maxHours,
        minY: 0,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: goalHours,
              color: AppColors.calmTeal.withValues(alpha: 0.7),
              strokeWidth: 1.5,
              dashArray: [6, 4],
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 2,
              getTitlesWidget: (val, _) => Text(
                '${val.toInt()}h',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (val, _) {
                final idx = val.toInt();
                if (idx < 0 || idx >= entries.length || idx % labelStep != 0) {
                  return const SizedBox.shrink();
                }
                final d = entries[idx].date;
                final text = isWeekly
                    ? DateFormat('E').format(d)
                    : DateFormat('M/d').format(d);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(entries.length, (i) {
          final hours = entries[i].durationMinutes / 60.0;
          final metGoal = hours >= goalHours - 0.25;
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: hours,
                width: entries.length <= 7 ? 20 : (entries.length <= 15 ? 10 : 6),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(6)),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: metGoal
                      ? [AppColors.softViolet, AppColors.calmTeal]
                      : [AppColors.royalPurple, AppColors.lavender],
                ),
              ),
            ],
          );
        }),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.cardSurfaceElevated,
            getTooltipItem: (group, _, rod, _) {
              final e = entries[group.x];
              return BarTooltipItem(
                '${DateFormat('MMM d').format(e.date)}\n${e.formattedDuration}',
                const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QualityLineChart extends StatelessWidget {
  final List<SleepEntry> entries;
  final bool isWeekly;

  const _QualityLineChart({
    required this.entries,
    required this.isWeekly,
  });

  @override
  Widget build(BuildContext context) {
    final labelStep = entries.length <= 7 ? 1 : (entries.length / 6).ceil();
    final spots = List.generate(
      entries.length,
      (i) => FlSpot(i.toDouble(), entries[i].qualityRating.toDouble()),
    );

    return LineChart(
      LineChartData(
        minY: 1,
        maxY: 5,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (val, _) => Text(
                '${val.toInt()}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (val, _) {
                final idx = val.toInt();
                if (idx < 0 || idx >= entries.length || idx % labelStep != 0) {
                  return const SizedBox.shrink();
                }
                final d = entries[idx].date;
                final text = isWeekly
                    ? DateFormat('E').format(d)
                    : DateFormat('M/d').format(d);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.moonlightGold,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                radius: 4,
                color: AppColors.moonlightGold,
                strokeWidth: 2,
                strokeColor: AppColors.midnightBlue,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.moonlightGold.withValues(alpha: 0.28),
                  AppColors.moonlightGold.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.cardSurfaceElevated,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final e = entries[spot.x.toInt()];
                return LineTooltipItem(
                  '${DateFormat('MMM d').format(e.date)}\n${e.qualityRating}/5 · ${e.mood}',
                  const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
