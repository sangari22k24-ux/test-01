import '../models/routine_item.dart';
import '../models/screen_time_settings.dart';
import '../models/sleep_entry.dart';
import '../models/sleep_tip.dart';
import 'sleep_analysis_service.dart';

class TipsEngineService {
  static List<SleepTip> _baseCatalog() {
    return const [
      // Daily Habits
      SleepTip(
        id: 'consistent_schedule',
        title: 'Keep a Consistent Sleep Schedule',
        description:
            'Waking up and going to bed at the same time every day trains your internal body clock, making it easier to fall asleep naturally.',
        actionableStep:
            'Aim to stay within 30 minutes of your bedtime and wake-up time, even on weekends.',
        category: TipCategory.dailyHabits,
      ),
      SleepTip(
        id: 'reduce_caffeine',
        title: 'Limit Caffeine After Mid-Afternoon',
        description:
            'Caffeine can stay active in your system for 6 to 8 hours and quietly reduce deep restorative sleep even if you fall asleep easily.',
        actionableStep:
            'Switch from coffee, tea, or energy drinks to herbal tea or water at least 8 hours before bed.',
        category: TipCategory.dailyHabits,
      ),
      SleepTip(
        id: 'morning_light',
        title: 'Seek Bright Morning Daylight',
        description:
            'Exposure to natural daylight shortly after waking helps anchor your circadian rhythm and signals melatonin release later that night.',
        actionableStep:
            'Spend 10–15 minutes outdoors or near a bright window within an hour of waking up.',
        category: TipCategory.dailyHabits,
      ),
      SleepTip(
        id: 'light_exercise',
        title: 'Move Your Body Earlier in the Day',
        description:
            'Regular daytime movement supports deeper sleep and calmer evenings, while intense late-night workouts can temporarily elevate alertness.',
        actionableStep:
            'Finish vigorous exercise at least 3 hours before bedtime; try gentle stretching instead at night.',
        category: TipCategory.dailyHabits,
      ),

      // Night Routine
      SleepTip(
        id: 'avoid_screens',
        title: 'Unplug From Screens Before Bed',
        description:
            'Bright blue light and stimulating feeds delay melatonin production and keep your mind alert when it needs to unwind.',
        actionableStep:
            'Place your phone on charge away from your pillow 45–60 minutes before sleep.',
        category: TipCategory.nightRoutine,
      ),
      SleepTip(
        id: 'wind_down_buffer',
        title: 'Build a Repeatable Wind-Down Hour',
        description:
            'Performing the same calming cues nightly teaches your brain that sleep is approaching, shortening the time it takes to drift off.',
        actionableStep:
            'Check off at least 3 activities from your Bedtime Routine every evening.',
        category: TipCategory.nightRoutine,
      ),
      SleepTip(
        id: 'dim_lights_early',
        title: 'Dim Overhead Lights at Dusk',
        description:
            'Warm, low lighting in the evening mirrors sunset cues and supports a smoother shift into sleep mode.',
        actionableStep:
            'Switch off bright ceiling bulbs 45 minutes before bed and use a warm bedside lamp.',
        category: TipCategory.nightRoutine,
      ),
      SleepTip(
        id: 'journal_worries',
        title: 'Write Down Tomorrow’s To-Dos',
        description:
            'Offloading racing thoughts onto paper clears mental loops so your mind does not keep rehearsing tasks at midnight.',
        actionableStep:
            'Add a brief reflection in your Sleep Diary notes before turning out the lights.',
        category: TipCategory.nightRoutine,
      ),

      // Relaxation
      SleepTip(
        id: 'breathing_478',
        title: 'Practise 4-7-8 Breathing',
        description:
            'Slow exhalations stimulate the parasympathetic nervous system, lowering your heart rate and easing bedtime tension.',
        actionableStep:
            'Inhale for 4 seconds, hold for 7, and exhale slowly for 8 seconds — repeat 4 cycles.',
        category: TipCategory.relaxation,
      ),
      SleepTip(
        id: 'body_scan',
        title: 'Try a Progressive Body Scan',
        description:
            'Releasing tension from toes to forehead helps dissolve physical stress accumulated throughout the day.',
        actionableStep:
            'Notice each muscle group for 5 seconds, gently tense, then exhale and let it soften.',
        category: TipCategory.relaxation,
      ),
      SleepTip(
        id: 'calming_audio',
        title: 'Use Gentle Soundscapes to Unwind',
        description:
            'Steady ambient audio like rain or warm white noise masks sudden household sounds and calms an active mind.',
        actionableStep:
            'Play a soothing track in Sleep Sounds with a 30- or 45-minute sleep timer.',
        category: TipCategory.relaxation,
      ),
      SleepTip(
        id: 'quiet_reading',
        title: 'Read Something Light Before Sleep',
        description:
            'Reading a printed book gives your mind a peaceful single focus away from glowing notifications.',
        actionableStep:
            'Enjoy 10–15 minutes of calm fiction or reflection before closing your eyes.',
        category: TipCategory.relaxation,
      ),

      // Sleep Environment
      SleepTip(
        id: 'cool_dark_room',
        title: 'Keep Your Bedroom Cool and Dark',
        description:
            'Your core body temperature naturally drops for sleep; a slightly cool, dark room supports uninterrupted rest.',
        actionableStep:
            'Aim for a comfortable cool room (around 18–20°C / 65–68°F) and block stray streetlights.',
        category: TipCategory.sleepEnvironment,
      ),
      SleepTip(
        id: 'quiet_space',
        title: 'Soften Disruptive Night Sounds',
        description:
            'Even brief traffic or hallway noises can trigger micro-awakenings without you fully noticing them.',
        actionableStep:
            'Close windows facing noise or run SleepSanctuary’s Warm White Noise at a gentle volume.',
        category: TipCategory.sleepEnvironment,
      ),
      SleepTip(
        id: 'bed_for_sleep',
        title: 'Reserve Your Bed for Rest',
        description:
            'Working or scrolling endlessly in bed weakens the mental link between your mattress and peaceful sleep.',
        actionableStep:
            'If you are awake after 20 minutes, sit calmly in dim light until drowsiness returns.',
        category: TipCategory.sleepEnvironment,
      ),
      SleepTip(
        id: 'comfort_bedding',
        title: 'Refresh Pillows and Breathable Bedding',
        description:
            'Comfortable neck support and breathable fabrics help prevent overheating and restless tossing during the night.',
        actionableStep:
            'Air out your bedroom daily and choose lightweight cotton or linen sheets.',
        category: TipCategory.sleepEnvironment,
      ),
    ];
  }

  /// Generates personalised tips grounded strictly in the user's real diary,
  /// routine, and screen-time reminder data.
  static List<SleepTip> generatePersonalizedTips({
    required List<SleepEntry> entries,
    required List<RoutineItem> routineItems,
    required int targetDurationMinutes,
    required ScreenTimeSettings screenTimeSettings,
    required Set<String> bookmarkedIds,
    DateTime? now,
  }) {
    final report = SleepAnalysisService.analyze(
      allEntries: entries,
      period: AnalysisPeriod.weekly,
      targetDurationMinutes: targetDurationMinutes,
      now: now,
    );

    final reasons = <String, ({String reason, int priority})>{};

    // Analyze actual diary signals
    if (report.bedtimeStdDevMinutes != null && report.bedtimeStdDevMinutes! > 35) {
      reasons['consistent_schedule'] = (
        reason:
            'Your logged bedtimes varied by ±${report.bedtimeStdDevMinutes!.round()} min this week.',
        priority: 100,
      );
    }

    if (report.averageDurationMinutes != null &&
        report.averageDurationMinutes! < targetDurationMinutes - 30) {
      reasons['wind_down_buffer'] = (
        reason:
            'Your average sleep (${SleepEntry.formatDuration(report.averageDurationMinutes!)}) is below your ${SleepEntry.formatDuration(targetDurationMinutes)} goal.',
        priority: 95,
      );
      reasons['morning_light'] = (
        reason:
            'Steady daylight helps rebuild momentum after shorter nights.',
        priority: 72,
      );
    }

    if (report.averageAwakenings != null && report.averageAwakenings! >= 1.5) {
      reasons['quiet_space'] = (
        reason:
            'You recorded ${report.averageAwakenings!.toStringAsFixed(1)} awakenings/night on average this week.',
        priority: 92,
      );
      reasons['cool_dark_room'] = (
        reason:
            'A cooler, darker bedroom may help reduce your recent night awakenings.',
        priority: 85,
      );
      reasons['reduce_caffeine'] = (
        reason:
            'Reducing afternoon caffeine can help lower fragmented sleep.',
        priority: 78,
      );
    }

    if (report.averageQuality != null && report.averageQuality! <= 3.0) {
      reasons['breathing_478'] = (
        reason:
            'Your recent sleep quality averaged ${report.averageQuality!.toStringAsFixed(1)} / 5 — calm breathing may help.',
        priority: 90,
      );
      reasons['body_scan'] = (
        reason:
            'Recommended for nights when sleep felt less restorative.',
        priority: 74,
      );
    }

    // Mood-based personalization
    final anxiousOrRestlessCount = report.entries
        .where((e) => e.mood == 'Anxious' || e.mood == 'Restless')
        .length;
    if (anxiousOrRestlessCount >= 1) {
      reasons['journal_worries'] = (
        reason:
            'You logged $anxiousOrRestlessCount anxious or restless night${anxiousOrRestlessCount > 1 ? 's' : ''} this week.',
        priority: 94,
      );
      reasons['calming_audio'] = (
        reason:
            'Ambient soundscapes can ease restless evenings.',
        priority: 82,
      );
    }

    // Screen time reminder & routine completion signals
    if (!screenTimeSettings.enabled) {
      reasons['avoid_screens'] = (
        reason:
            'Your bedtime Screen Time Reminder is currently turned off.',
        priority: 88,
      );
    }

    final enabledItems = routineItems.where((i) => i.isEnabled).toList();
    final completedCount = enabledItems.where((i) => i.isCompletedToday).length;
    if (enabledItems.isNotEmpty && completedCount < enabledItems.length) {
      reasons.putIfAbsent(
        'wind_down_buffer',
        () => (
          reason:
              'You’ve completed $completedCount of ${enabledItems.length} routine steps today.',
          priority: 65,
        ),
      );
    }

    final readingItem = routineItems.where((i) => i.id == 'reading').firstOrNull;
    if (readingItem != null && !readingItem.isEnabled) {
      reasons['quiet_reading'] = (
        reason: 'Adding a brief reading step could enrich your wind-down.',
        priority: 60,
      );
    }

    final result = _baseCatalog().map((tip) {
      final match = reasons[tip.id];
      return tip.copyWith(
        personalizedReason: match?.reason,
        priority: match?.priority ?? 0,
        isBookmarked: bookmarkedIds.contains(tip.id),
      );
    }).toList();

    result.sort((a, b) {
      final pCmp = b.priority.compareTo(a.priority);
      if (pCmp != 0) return pCmp;
      if (a.isBookmarked != b.isBookmarked) {
        return a.isBookmarked ? -1 : 1;
      }
      return a.title.compareTo(b.title);
    });

    return result;
  }
}
