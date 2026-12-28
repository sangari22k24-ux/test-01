import 'dart:math' as math;
import '../models/sleep_entry.dart';

enum AnalysisPeriod {
  weekly('Weekly', 7),
  monthly('Monthly', 30);

  final String label;
  final int days;
  const AnalysisPeriod(this.label, this.days);
}

class SleepAnalysisReport {
  final AnalysisPeriod period;
  final List<SleepEntry> entries; // Sorted oldest -> newest within period
  final int? averageDurationMinutes;
  final double? averageQuality;
  final double? averageAwakenings;
  final int? averageBedtimeMinutes; // Circular mean in minutes from midnight
  final int? averageWakeMinutes;
  final double? bedtimeStdDevMinutes;
  final double? wakeStdDevMinutes;
  final int? bedtimeConsistencyScore; // 0-100 derived from std dev
  final int? wakeConsistencyScore; // 0-100 derived from std dev
  final int targetDurationMinutes;
  final List<String> insights;

  const SleepAnalysisReport({
    required this.period,
    required this.entries,
    required this.averageDurationMinutes,
    required this.averageQuality,
    required this.averageAwakenings,
    required this.averageBedtimeMinutes,
    required this.averageWakeMinutes,
    required this.bedtimeStdDevMinutes,
    required this.wakeStdDevMinutes,
    required this.bedtimeConsistencyScore,
    required this.wakeConsistencyScore,
    required this.targetDurationMinutes,
    required this.insights,
  });

  bool get hasEntries => entries.isNotEmpty;
  bool get hasEnoughForTrends => entries.length >= 2;
}

class SleepAnalysisService {
  /// Converts minutes from midnight (0..1439) to a circular mean in minutes (0..1439).
  /// Properly handles bedtimes straddling midnight (e.g., 23:45 and 00:15 => 00:00).
  static int circularMeanMinutes(List<int> minutesList) {
    double sumSin = 0;
    double sumCos = 0;
    const double twoPiOverDay = 2 * math.pi / 1440.0;
    for (final m in minutesList) {
      final angle = m * twoPiOverDay;
      sumSin += math.sin(angle);
      sumCos += math.cos(angle);
    }
    double meanAngle = math.atan2(sumSin / minutesList.length, sumCos / minutesList.length);
    if (meanAngle < 0) {
      meanAngle += 2 * math.pi;
    }
    return (meanAngle / twoPiOverDay).round() % 1440;
  }

  /// Signed shortest difference between two times on a 24h clock (-720..+720 min).
  static int circularDiffMinutes(int a, int b) {
    int diff = (a - b) % 1440;
    if (diff > 720) diff -= 1440;
    if (diff < -720) diff += 1440;
    return diff;
  }

  /// Standard deviation in minutes relative to the circular mean.
  static double circularStdDevMinutes(List<int> minutesList) {
    if (minutesList.length < 2) return 0;
    final mean = circularMeanMinutes(minutesList);
    double sumSq = 0;
    for (final m in minutesList) {
      final d = circularDiffMinutes(m, mean);
      sumSq += d * d;
    }
    return math.sqrt(sumSq / minutesList.length);
  }

  /// Maps standard deviation (minutes) to an intuitive 0-100 consistency percentage.
  /// 0 min variance => 100%, 15 min => ~92%, 30 min => ~80%, 60 min => ~60%, 120+ min => ~20%.
  static int consistencyScoreFromStdDev(double stdDevMinutes) {
    final score = 100.0 - (stdDevMinutes / 1.5);
    return score.round().clamp(10, 100);
  }

  static String formatMinutesFromMidnight(int minutes) {
    final normalized = (minutes % 1440 + 1440) % 1440;
    return SleepEntry.formatClock(normalized ~/ 60, normalized % 60);
  }

  static List<SleepEntry> filterByWindow(
    List<SleepEntry> allEntries, {
    required DateTime referenceDate,
    required int daysBackStart, // e.g., 6 for last 7 days inclusive
    int daysBackEnd = 0,
  }) {
    final ref = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
    final start = ref.subtract(Duration(days: daysBackStart));
    final end = ref.subtract(Duration(days: daysBackEnd));

    final filtered = allEntries.where((entry) {
      final d = DateTime(entry.date.year, entry.date.month, entry.date.day);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();

    filtered.sort((a, b) => a.date.compareTo(b.date));
    return filtered;
  }

  /// Analyses only the actual SleepDiary records provided. Never fabricates data.
  static SleepAnalysisReport analyze({
    required List<SleepEntry> allEntries,
    required AnalysisPeriod period,
    required int targetDurationMinutes,
    DateTime? now,
  }) {
    final refDate = now ?? DateTime.now();
    final current = filterByWindow(
      allEntries,
      referenceDate: refDate,
      daysBackStart: period.days - 1,
      daysBackEnd: 0,
    );
    final previous = filterByWindow(
      allEntries,
      referenceDate: refDate,
      daysBackStart: period.days * 2 - 1,
      daysBackEnd: period.days,
    );

    if (current.isEmpty) {
      return SleepAnalysisReport(
        period: period,
        entries: const [],
        averageDurationMinutes: null,
        averageQuality: null,
        averageAwakenings: null,
        averageBedtimeMinutes: null,
        averageWakeMinutes: null,
        bedtimeStdDevMinutes: null,
        wakeStdDevMinutes: null,
        bedtimeConsistencyScore: null,
        wakeConsistencyScore: null,
        targetDurationMinutes: targetDurationMinutes,
        insights: [
          'No sleep diary entries recorded for the last ${period.days} days yet.',
          'Log your first night in the Sleep Diary to unlock real averages, charts, and consistency insights.',
        ],
      );
    }

    final totalDur = current.fold<int>(0, (sum, e) => sum + e.durationMinutes);
    final avgDur = (totalDur / current.length).round();

    final totalQual = current.fold<int>(0, (sum, e) => sum + e.qualityRating);
    final avgQual = totalQual / current.length;

    final totalAwake = current.fold<int>(0, (sum, e) => sum + e.nightAwakenings);
    final avgAwake = totalAwake / current.length;

    final bedtimes = current.map((e) => e.bedtimeMinutesFromMidnight).toList();
    final wakeTimes = current.map((e) => e.wakeMinutesFromMidnight).toList();

    final avgBed = circularMeanMinutes(bedtimes);
    final avgWake = circularMeanMinutes(wakeTimes);

    double? bedStd;
    double? wakeStd;
    int? bedScore;
    int? wakeScore;
    if (current.length >= 2) {
      bedStd = circularStdDevMinutes(bedtimes);
      wakeStd = circularStdDevMinutes(wakeTimes);
      bedScore = consistencyScoreFromStdDev(bedStd);
      wakeScore = consistencyScoreFromStdDev(wakeStd);
    }

    final insights = _buildInsights(
      period: period,
      current: current,
      previous: previous,
      avgDur: avgDur,
      avgQual: avgQual,
      avgAwake: avgAwake,
      bedStd: bedStd,
      wakeStd: wakeStd,
      targetDurationMinutes: targetDurationMinutes,
    );

    return SleepAnalysisReport(
      period: period,
      entries: current,
      averageDurationMinutes: avgDur,
      averageQuality: avgQual,
      averageAwakenings: avgAwake,
      averageBedtimeMinutes: avgBed,
      averageWakeMinutes: avgWake,
      bedtimeStdDevMinutes: bedStd,
      wakeStdDevMinutes: wakeStd,
      bedtimeConsistencyScore: bedScore,
      wakeConsistencyScore: wakeScore,
      targetDurationMinutes: targetDurationMinutes,
      insights: insights,
    );
  }

  static List<String> _buildInsights({
    required AnalysisPeriod period,
    required List<SleepEntry> current,
    required List<SleepEntry> previous,
    required int avgDur,
    required double avgQual,
    required double avgAwake,
    required double? bedStd,
    required double? wakeStd,
    required int targetDurationMinutes,
  }) {
    final insights = <String>[];
    final windowWord = period == AnalysisPeriod.weekly ? 'week' : 'month';
    final prevWindowWord = period == AnalysisPeriod.weekly ? 'last week' : 'the prior month';

    // 1. Goal comparison insight
    final durDiff = avgDur - targetDurationMinutes;
    if (durDiff.abs() <= 20) {
      insights.add(
        'Your average sleep (${SleepEntry.formatDuration(avgDur)}) is right on track with your ${SleepEntry.formatDuration(targetDurationMinutes)} goal this $windowWord.',
      );
    } else if (durDiff < 0) {
      insights.add(
        'You averaged ${SleepEntry.formatDuration(avgDur)} this $windowWord — ${SleepEntry.formatDuration(durDiff.abs())} below your ${SleepEntry.formatDuration(targetDurationMinutes)} goal.',
      );
    } else {
      insights.add(
        'You averaged ${SleepEntry.formatDuration(avgDur)} this $windowWord — ${SleepEntry.formatDuration(durDiff)} above your ${SleepEntry.formatDuration(targetDurationMinutes)} goal.',
      );
    }

    // 2. Bedtime consistency insight
    if (bedStd == null) {
      insights.add(
        'Log at least 2 nights this $windowWord to calculate your bedtime and wake-up consistency.',
      );
    } else if (previous.length >= 2) {
      final prevBedStd = circularStdDevMinutes(
        previous.map((e) => e.bedtimeMinutesFromMidnight).toList(),
      );
      if (bedStd + 5 < prevBedStd) {
        insights.add(
          'Your bedtime was more consistent this $windowWord (±${bedStd.round()} min vs ±${prevBedStd.round()} min $prevWindowWord).',
        );
      } else if (bedStd > prevBedStd + 10) {
        insights.add(
          'Your bedtime varied more this $windowWord (±${bedStd.round()} min vs ±${prevBedStd.round()} min $prevWindowWord). A steady wind-down reminder may help.',
        );
      } else {
        insights.add(
          'Your bedtime stayed steady at ±${bedStd.round()} min variance compared to $prevWindowWord.',
        );
      }
    } else {
      if (bedStd <= 25) {
        insights.add(
          'Great rhythm! Your bedtime varied by only ±${bedStd.round()} min across your logged nights.',
        );
      } else if (bedStd <= 50) {
        insights.add(
          'Your bedtime varied by ±${bedStd.round()} min this $windowWord. Aiming within 30 minutes helps reinforce your sleep clock.',
        );
      } else {
        insights.add(
          'Your bedtime shifted by ±${bedStd.round()} min this $windowWord. Setting a bedtime routine alarm can help stabilise your schedule.',
        );
      }
    }

    // 3. Sleep quality trend insight
    if (previous.isNotEmpty) {
      final prevAvgQual =
          previous.fold<int>(0, (s, e) => s + e.qualityRating) / previous.length;
      final qDiff = avgQual - prevAvgQual;
      if (qDiff >= 0.4) {
        insights.add(
          'Sleep quality improved from ${prevAvgQual.toStringAsFixed(1)} to ${avgQual.toStringAsFixed(1)} / 5 compared to $prevWindowWord.',
        );
      } else if (qDiff <= -0.4) {
        insights.add(
          'Sleep quality dipped from ${prevAvgQual.toStringAsFixed(1)} to ${avgQual.toStringAsFixed(1)} / 5 compared to $prevWindowWord.',
        );
      }
    }

    // 4. Night awakenings insight
    if (avgAwake >= 2.0) {
      insights.add(
        'You logged an average of ${avgAwake.toStringAsFixed(1)} night awakenings. Check bedroom temperature, noise masking, or late evening caffeine.',
      );
    } else if (avgAwake <= 0.5 && current.length >= 2) {
      insights.add(
        'Minimal disruptions recorded (${avgAwake.toStringAsFixed(1)} awakenings/night on average).',
      );
    }

    // 5. Wake consistency note when notable
    if (wakeStd != null && wakeStd <= 20 && current.length >= 3) {
      insights.add(
        'Your wake-up time was very consistent (±${wakeStd.round()} min) — a strong anchor for your circadian rhythm.',
      );
    }

    return insights;
  }
}
