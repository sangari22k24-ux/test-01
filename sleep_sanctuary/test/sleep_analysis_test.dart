import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sanctuary/models/sleep_entry.dart';
import 'package:sleep_sanctuary/services/sleep_analysis_service.dart';

SleepEntry _makeEntry({
  required DateTime date,
  required int bedH,
  required int bedM,
  required int wakeH,
  required int wakeM,
  int quality = 4,
  String mood = 'Calm',
  int awakenings = 0,
}) {
  return SleepEntry(
    date: date,
    bedtimeHour: bedH,
    bedtimeMinute: bedM,
    wakeHour: wakeH,
    wakeMinute: wakeM,
    durationMinutes: SleepEntry.calculateDurationMinutes(
      bedtimeHour: bedH,
      bedtimeMinute: bedM,
      wakeHour: wakeH,
      wakeMinute: wakeM,
    ),
    qualityRating: quality,
    mood: mood,
    nightAwakenings: awakenings,
    notes: '',
    createdAt: date,
  );
}

void main() {
  group('SleepEntry duration calculations', () {
    test('calculates overnight duration crossing midnight accurately', () {
      final mins = SleepEntry.calculateDurationMinutes(
        bedtimeHour: 23,
        bedtimeMinute: 15,
        wakeHour: 7,
        wakeMinute: 0,
      );
      expect(mins, 465);
      expect(SleepEntry.formatDuration(mins), '7h 45m');
    });

    test('calculates same-day morning nap duration', () {
      final mins = SleepEntry.calculateDurationMinutes(
        bedtimeHour: 13,
        bedtimeMinute: 0,
        wakeHour: 14,
        wakeMinute: 30,
      );
      expect(mins, 90);
      expect(SleepEntry.formatDuration(mins), '1h 30m');
    });
  });

  group('SleepAnalysisService', () {
    test('returns honest empty report when no entries exist', () {
      final report = SleepAnalysisService.analyze(
        allEntries: const [],
        period: AnalysisPeriod.weekly,
        targetDurationMinutes: 480,
        now: DateTime(2026, 12, 28),
      );
      expect(report.hasEntries, isFalse);
      expect(report.averageDurationMinutes, isNull);
      expect(report.averageQuality, isNull);
      expect(report.bedtimeConsistencyScore, isNull);
      expect(report.insights.first, contains('No sleep diary entries'));
    });

    test('handles midnight wrap-around for bedtime circular mean', () {
      final mean = SleepAnalysisService.circularMeanMinutes([23 * 60 + 45, 15]);
      // Expected around 00:00 (0 or 1440 mod 1440)
      expect(mean == 0 || mean == 1439 || mean == 1, isTrue);

      final std = SleepAnalysisService.circularStdDevMinutes([23 * 60 + 45, 15]);
      expect(std, closeTo(15.0, 1.0));
    });

    test('detects improved bedtime consistency compared to prior week', () {
      final now = DateTime(2026, 12, 28);
      final entries = [
        // Prior week: erratic bedtimes (21:30, 00:30, 22:00)
        _makeEntry(
          date: DateTime(2026, 12, 16),
          bedH: 21,
          bedM: 30,
          wakeH: 6,
          wakeM: 30,
          quality: 3,
        ),
        _makeEntry(
          date: DateTime(2026, 12, 18),
          bedH: 0,
          bedM: 30,
          wakeH: 7,
          wakeM: 30,
          quality: 2,
        ),
        _makeEntry(
          date: DateTime(2026, 12, 20),
          bedH: 22,
          bedM: 0,
          wakeH: 6,
          wakeM: 45,
          quality: 3,
        ),
        // Current week: very steady bedtimes (22:30, 22:35, 22:25)
        _makeEntry(
          date: DateTime(2026, 12, 24),
          bedH: 22,
          bedM: 30,
          wakeH: 6,
          wakeM: 30,
          quality: 4,
        ),
        _makeEntry(
          date: DateTime(2026, 12, 26),
          bedH: 22,
          bedM: 35,
          wakeH: 6,
          wakeM: 35,
          quality: 5,
        ),
        _makeEntry(
          date: DateTime(2026, 12, 28),
          bedH: 22,
          bedM: 25,
          wakeH: 6,
          wakeM: 25,
          quality: 5,
        ),
      ];

      final report = SleepAnalysisService.analyze(
        allEntries: entries,
        period: AnalysisPeriod.weekly,
        targetDurationMinutes: 480,
        now: now,
      );

      expect(report.hasEntries, isTrue);
      expect(report.entries.length, 3);
      expect(report.bedtimeConsistencyScore!, greaterThan(90));
      expect(
        report.insights.any(
          (msg) => msg.contains('Your bedtime was more consistent this week'),
        ),
        isTrue,
      );
      expect(
        report.insights.any((msg) => msg.contains('Sleep quality improved')),
        isTrue,
      );
    });
  });
}
