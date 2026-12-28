enum TipCategory {
  dailyHabits('Daily Habits'),
  nightRoutine('Night Routine'),
  relaxation('Relaxation'),
  sleepEnvironment('Sleep Environment');

  final String label;
  const TipCategory(this.label);
}

class SleepTip {
  final String id;
  final String title;
  final String description;
  final String actionableStep;
  final TipCategory category;
  final String? personalizedReason;
  final int priority; // Higher shows first when personalized
  final bool isBookmarked;

  const SleepTip({
    required this.id,
    required this.title,
    required this.description,
    required this.actionableStep,
    required this.category,
    this.personalizedReason,
    this.priority = 0,
    this.isBookmarked = false,
  });

  bool get isPersonalized => personalizedReason != null && personalizedReason!.isNotEmpty;

  SleepTip copyWith({
    String? personalizedReason,
    int? priority,
    bool? isBookmarked,
  }) {
    return SleepTip(
      id: id,
      title: title,
      description: description,
      actionableStep: actionableStep,
      category: category,
      personalizedReason: personalizedReason ?? this.personalizedReason,
      priority: priority ?? this.priority,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
