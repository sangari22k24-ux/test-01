class SleepEntry {
  final int? id;
  final DateTime date; // The wake-up / diary date (yyyy-MM-dd)
  final int bedtimeHour;
  final int bedtimeMinute;
  final int wakeHour;
  final int wakeMinute;
  final int durationMinutes;
  final int qualityRating; // 1 to 5
  final String mood;
  final int nightAwakenings;
  final String notes;
  final DateTime createdAt;

  const SleepEntry({
    this.id,
    required this.date,
    required this.bedtimeHour,
    required this.bedtimeMinute,
    required this.wakeHour,
    required this.wakeMinute,
    required this.durationMinutes,
    required this.qualityRating,
    required this.mood,
    required this.nightAwakenings,
    required this.notes,
    required this.createdAt,
  });

  static const List<String> moodOptions = [
    'Refreshed',
    'Calm',
    'Neutral',
    'Tired',
    'Restless',
    'Anxious',
  ];

  /// Computes sleep duration in minutes handling overnight wrap-around.
  /// Example: bedtime 23:15, wake 07:00 => 465 minutes (7h 45m).
  static int calculateDurationMinutes({
    required int bedtimeHour,
    required int bedtimeMinute,
    required int wakeHour,
    required int wakeMinute,
  }) {
    final bedTotal = bedtimeHour * 60 + bedtimeMinute;
    final wakeTotal = wakeHour * 60 + wakeMinute;
    int diff = wakeTotal - bedTotal;
    if (diff <= 0) {
      diff += 24 * 60;
    }
    return diff;
  }

  static String formatDuration(int totalMinutes) {
    if (totalMinutes <= 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  static String formatClock(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  String get dateKey =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String get formattedDuration => formatDuration(durationMinutes);
  String get formattedBedtime => formatClock(bedtimeHour, bedtimeMinute);
  String get formattedWakeTime => formatClock(wakeHour, wakeMinute);

  int get bedtimeMinutesFromMidnight => bedtimeHour * 60 + bedtimeMinute;
  int get wakeMinutesFromMidnight => wakeHour * 60 + wakeMinute;

  SleepEntry copyWith({
    int? id,
    DateTime? date,
    int? bedtimeHour,
    int? bedtimeMinute,
    int? wakeHour,
    int? wakeMinute,
    int? durationMinutes,
    int? qualityRating,
    String? mood,
    int? nightAwakenings,
    String? notes,
    DateTime? createdAt,
  }) {
    final newBedH = bedtimeHour ?? this.bedtimeHour;
    final newBedM = bedtimeMinute ?? this.bedtimeMinute;
    final newWakeH = wakeHour ?? this.wakeHour;
    final newWakeM = wakeMinute ?? this.wakeMinute;
    return SleepEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      bedtimeHour: newBedH,
      bedtimeMinute: newBedM,
      wakeHour: newWakeH,
      wakeMinute: newWakeM,
      durationMinutes: durationMinutes ??
          calculateDurationMinutes(
            bedtimeHour: newBedH,
            bedtimeMinute: newBedM,
            wakeHour: newWakeH,
            wakeMinute: newWakeM,
          ),
      qualityRating: qualityRating ?? this.qualityRating,
      mood: mood ?? this.mood,
      nightAwakenings: nightAwakenings ?? this.nightAwakenings,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date_key': dateKey,
      'bedtime_hour': bedtimeHour,
      'bedtime_minute': bedtimeMinute,
      'wake_hour': wakeHour,
      'wake_minute': wakeMinute,
      'duration_minutes': durationMinutes,
      'quality_rating': qualityRating,
      'mood': mood,
      'night_awakenings': nightAwakenings,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SleepEntry.fromMap(Map<String, dynamic> map) {
    final parts = (map['date_key'] as String).split('-');
    return SleepEntry(
      id: map['id'] as int?,
      date: DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      ),
      bedtimeHour: map['bedtime_hour'] as int,
      bedtimeMinute: map['bedtime_minute'] as int,
      wakeHour: map['wake_hour'] as int,
      wakeMinute: map['wake_minute'] as int,
      durationMinutes: map['duration_minutes'] as int,
      qualityRating: map['quality_rating'] as int,
      mood: map['mood'] as String,
      nightAwakenings: map['night_awakenings'] as int,
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
