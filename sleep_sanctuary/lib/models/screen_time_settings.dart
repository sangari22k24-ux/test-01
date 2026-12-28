import 'sleep_entry.dart';

class ScreenTimeSettings {
  final bool enabled;
  final int leadMinutesBeforeBedtime; // e.g., 15, 30, 45, 60, 90
  final bool useCustomTime;
  final int customHour;
  final int customMinute;
  final bool repeatDaily;
  final int messageIndex;

  const ScreenTimeSettings({
    this.enabled = true,
    this.leadMinutesBeforeBedtime = 60,
    this.useCustomTime = false,
    this.customHour = 21,
    this.customMinute = 30,
    this.repeatDaily = true,
    this.messageIndex = 0,
  });

  static const List<int> leadTimeOptions = [15, 30, 45, 60, 90];

  static const List<String> encouragingMessages = [
    'Time to dim your screen and let your mind settle for deeper sleep.',
    'Give your eyes a peaceful break — swap scrolling for a book or soft music.',
    'Your bedtime sanctuary is calling. Park your phone for a calmer tomorrow.',
    'Blue light waits for no one. Lower brightness and start winding down now.',
    'A quiet hour before bed helps you fall asleep faster and wake up refreshed.',
  ];

  String get activeMessage =>
      encouragingMessages[messageIndex.clamp(0, encouragingMessages.length - 1)];

  ({int hour, int minute}) effectiveReminderTime({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) {
    if (useCustomTime) {
      return (hour: customHour, minute: customMinute);
    }
    final total =
        (bedtimeHour * 60 + bedtimeMinute - leadMinutesBeforeBedtime + 1440) %
            1440;
    return (hour: total ~/ 60, minute: total % 60);
  }

  String formattedReminderTime({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) {
    final t = effectiveReminderTime(
      bedtimeHour: bedtimeHour,
      bedtimeMinute: bedtimeMinute,
    );
    return SleepEntry.formatClock(t.hour, t.minute);
  }

  ScreenTimeSettings copyWith({
    bool? enabled,
    int? leadMinutesBeforeBedtime,
    bool? useCustomTime,
    int? customHour,
    int? customMinute,
    bool? repeatDaily,
    int? messageIndex,
  }) {
    return ScreenTimeSettings(
      enabled: enabled ?? this.enabled,
      leadMinutesBeforeBedtime:
          leadMinutesBeforeBedtime ?? this.leadMinutesBeforeBedtime,
      useCustomTime: useCustomTime ?? this.useCustomTime,
      customHour: customHour ?? this.customHour,
      customMinute: customMinute ?? this.customMinute,
      repeatDaily: repeatDaily ?? this.repeatDaily,
      messageIndex: messageIndex ?? this.messageIndex,
    );
  }
}
