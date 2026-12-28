import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/diary_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/routine_provider.dart';
import '../../services/sleep_analysis_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/moon_stars_illustration.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/starfield_background.dart';
import '../screen_time/screen_time_screen.dart';
import '../settings/settings_screen.dart';
import '../tips/tips_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  String _greetingForHour(int hour) {
    if (hour < 5) return 'Peaceful night';
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Sweet rest ahead';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final routine = context.watch<RoutineProvider>();
    final diary = context.watch<DiaryProvider>();
    final notifications = context.watch<NotificationProvider>();

    final now = DateTime.now();
    final dateLabel = DateFormat('EEEE, MMMM d').format(now);
    final weeklyReport = diary.analyze(
      period: AnalysisPeriod.weekly,
      targetDurationMinutes: routine.targetSleepDurationMinutes,
    );
    final latestEntry = diary.latestEntry;

    final qualitySummary = weeklyReport.averageQuality != null
        ? '${weeklyReport.averageQuality!.toStringAsFixed(1)} / 5 avg (7d)'
        : latestEntry != null
            ? '${latestEntry.qualityRating} / 5 latest'
            : 'No entries yet';

    final screenReminderLabel = notifications.settings.enabled
        ? 'On · ${notifications.settings.formattedReminderTime(bedtimeHour: routine.bedtimeHour, bedtimeMinute: routine.bedtimeMinute)}'
        : 'Off';

    return StarfieldBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting & profile button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateLabel.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                            color: AppColors.lavender,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_greetingForHour(now.hour)}, ${user?.firstName ?? 'Dreamer'}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Settings & Account',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.cardSurfaceElevated,
                      foregroundColor: AppColors.paleLavender,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero card with moon & stars illustration + sleep goals
              SanctuaryCard(
                gradient: AppColors.heroCardGradient,
                padding: const EdgeInsets.all(20),
                borderColor: AppColors.lavender.withValues(alpha: 0.32),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.royalPurple
                                      .withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'Tonight’s Sleep Goal',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.paleLavender,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                routine.formattedTargetDuration,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Target: ${routine.formattedBedtime} → ${routine.formattedWakeTime}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const MoonStarsIllustration(size: 92, showClouds: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _GoalStat(
                            icon: Icons.bedtime_rounded,
                            label: 'Bedtime',
                            value: routine.formattedBedtime,
                          ),
                        ),
                        Expanded(
                          child: _GoalStat(
                            icon: Icons.wb_sunny_outlined,
                            label: 'Wake-up',
                            value: routine.formattedWakeTime,
                          ),
                        ),
                        Expanded(
                          child: _GoalStat(
                            icon: Icons.star_rounded,
                            label: 'Quality',
                            value: qualitySummary,
                            valueColor: AppColors.moonlightGold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Wind-down progress & Screen time quick banner
              SanctuaryCard(
                onTap: () => onNavigateTab(1),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: routine.completionProgress,
                            strokeWidth: 4,
                            backgroundColor: const Color(0xFF282F5C),
                            color: AppColors.calmTeal,
                          ),
                          Text(
                            '${routine.completedTodayCount}/${routine.enabledItems.length}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Evening Wind-Down Checklist',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            routine.enabledItems.isEmpty
                                ? 'Enable steps to build your schedule'
                                : routine.completedTodayCount ==
                                        routine.enabledItems.length
                                    ? 'All done for tonight — rest well!'
                                    : '${routine.enabledItems.length - routine.completedTodayCount} step(s) left before ${routine.formattedBedtime}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.lavender,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const SectionHeader(title: 'Explore Your Sanctuary'),
              const SizedBox(height: 12),

              // Responsive Navigation Cards Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 500;
                  final crossAxisCount = isWide ? 3 : 2;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.15 : 1.08,
                    children: [
                      _NavCard(
                        icon: Icons.self_improvement_rounded,
                        title: 'Bedtime Routine',
                        subtitle: 'Wind-down schedule & checklist',
                        accentColor: const Color(0xFF7B61D6),
                        onTap: () => onNavigateTab(1),
                      ),
                      _NavCard(
                        icon: Icons.spa_rounded,
                        title: 'Sleep Sounds',
                        subtitle: 'Rain, waves, forest & lullaby',
                        accentColor: const Color(0xFF3E7CA6),
                        onTap: () => onNavigateTab(2),
                      ),
                      _NavCard(
                        icon: Icons.menu_book_rounded,
                        title: 'Sleep Diary',
                        subtitle: latestEntry != null
                            ? 'Latest: ${latestEntry.formattedDuration}'
                            : 'Log tonight’s rest',
                        accentColor: const Color(0xFF5A52B5),
                        onTap: () => onNavigateTab(3),
                      ),
                      _NavCard(
                        icon: Icons.insights_rounded,
                        title: 'Sleep Analysis',
                        subtitle: weeklyReport.hasEntries
                            ? '${weeklyReport.entries.length} nights this week'
                            : 'Weekly & monthly charts',
                        accentColor: const Color(0xFF47888E),
                        onTap: () => onNavigateTab(4),
                      ),
                      _NavCard(
                        icon: Icons.lightbulb_outline_rounded,
                        title: 'Healthy Sleep Tips',
                        subtitle: 'Personalised guidance',
                        accentColor: const Color(0xFF8B62B8),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const TipsScreen(),
                            ),
                          );
                        },
                      ),
                      _NavCard(
                        icon: Icons.phonelink_erase_rounded,
                        title: 'Screen Reminder',
                        subtitle: screenReminderLabel,
                        accentColor: const Color(0xFF62509E),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ScreenTimeScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Honest summary card for latest diary record
              if (latestEntry != null)
                SanctuaryCard(
                  onTap: () => onNavigateTab(3),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.moonlightGold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.nights_stay_rounded,
                          color: AppColors.moonlightGold,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Last Logged Night · ${DateFormat('MMM d').format(latestEntry.date)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${latestEntry.formattedDuration} · ${latestEntry.qualityRating}/5 · ${latestEntry.mood}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _GoalStat({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13.5, color: AppColors.lavender),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _NavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SanctuaryCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accentColor.withValues(alpha: 0.28),
          AppColors.cardSurface.withValues(alpha: 0.94),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.30),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.paleLavender.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(icon, color: AppColors.paleLavender, size: 23),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
