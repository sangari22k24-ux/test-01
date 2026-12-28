import 'sleep_entry.dart';

class RoutineItem {
  final String id;
  final String title;
  final String subtitle;
  final int minutesBeforeBedtime;
  final int durationMinutes;
  final String iconKey;
  final bool isEnabled;
  final bool reminderEnabled;
  final bool isCustom;
  final bool isCompletedToday;

  const RoutineItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.minutesBeforeBedtime,
    required this.durationMinutes,
    required this.iconKey,
    this.isEnabled = true,
    this.reminderEnabled = false,
    this.isCustom = false,
    this.isCompletedToday = false,
  });

  /// Returns scheduled clock time working backwards from target bedtime.
  ({int hour, int minute}) scheduledTime({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) {
    final total =
        (bedtimeHour * 60 + bedtimeMinute - minutesBeforeBedtime + 1440) % 1440;
    return (hour: total ~/ 60, minute: total % 60);
  }

  String formattedScheduledTime({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) {
    final t = scheduledTime(
      bedtimeHour: bedtimeHour,
      bedtimeMinute: bedtimeMinute,
    );
    return SleepEntry.formatClock(t.hour, t.minute);
  }

  RoutineItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    int? minutesBeforeBedtime,
    int? durationMinutes,
    String? iconKey,
    bool? isEnabled,
    bool? reminderEnabled,
    bool? isCustom,
    bool? isCompletedToday,
  }) {
    return RoutineItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      minutesBeforeBedtime: minutesBeforeBedtime ?? this.minutesBeforeBedtime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      iconKey: iconKey ?? this.iconKey,
      isEnabled: isEnabled ?? this.isEnabled,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isCustom: isCustom ?? this.isCustom,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'minutes_before_bedtime': minutesBeforeBedtime,
      'duration_minutes': durationMinutes,
      'icon_key': iconKey,
      'is_enabled': isEnabled ? 1 : 0,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'is_custom': isCustom ? 1 : 0,
    };
  }

  factory RoutineItem.fromMap(
    Map<String, dynamic> map, {
    bool isCompletedToday = false,
  }) {
    return RoutineItem(
      id: map['id'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      minutesBeforeBedtime: map['minutes_before_bedtime'] as int,
      durationMinutes: map['duration_minutes'] as int,
      iconKey: map['icon_key'] as String,
      isEnabled: (map['is_enabled'] as int) == 1,
      reminderEnabled: (map['reminder_enabled'] as int) == 1,
      isCustom: (map['is_custom'] as int) == 1,
      isCompletedToday: isCompletedToday,
    );
  }

  static List<RoutineItem> defaultItems() {
    return const [
      RoutineItem(
        id: 'avoid_screens',
        title: 'Avoid Screens',
        subtitle: 'Put away phones, tablets, and bright TVs to protect melatonin.',
        minutesBeforeBedtime: 60,
        durationMinutes: 60,
        iconKey: 'phone_off',
        isEnabled: true,
        reminderEnabled: true,
      ),
      RoutineItem(
        id: 'dim_lights',
        title: 'Dim Lights',
        subtitle: 'Switch to warm lamps or soft ambient light around your room.',
        minutesBeforeBedtime: 45,
        durationMinutes: 5,
        iconKey: 'light',
        isEnabled: true,
        reminderEnabled: false,
      ),
      RoutineItem(
        id: 'reading',
        title: 'Quiet Reading',
        subtitle: 'Read a physical book or calm magazine to slow racing thoughts.',
        minutesBeforeBedtime: 35,
        durationMinutes: 15,
        iconKey: 'book',
        isEnabled: true,
        reminderEnabled: false,
      ),
      RoutineItem(
        id: 'meditation',
        title: 'Mindful Meditation',
        subtitle: 'Release the day with a gentle body scan or gratitude reflection.',
        minutesBeforeBedtime: 20,
        durationMinutes: 10,
        iconKey: 'meditation',
        isEnabled: true,
        reminderEnabled: false,
      ),
      RoutineItem(
        id: 'breathing',
        title: '4-7-8 Breathing',
        subtitle: 'Slow your heart rate with calm, steady nasal breathing cycles.',
        minutesBeforeBedtime: 10,
        durationMinutes: 5,
        iconKey: 'breathing',
        isEnabled: true,
        reminderEnabled: false,
      ),
    ];
  }
}
