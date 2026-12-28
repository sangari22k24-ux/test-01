import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/sleep_tip.dart';
import '../../providers/diary_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/routine_provider.dart';
import '../../providers/tips_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  TipCategory? _selectedCategory; // null = All

  IconData _iconForCategory(TipCategory category) {
    switch (category) {
      case TipCategory.dailyHabits:
        return Icons.wb_sunny_outlined;
      case TipCategory.nightRoutine:
        return Icons.nights_stay_outlined;
      case TipCategory.relaxation:
        return Icons.self_improvement_rounded;
      case TipCategory.sleepEnvironment:
        return Icons.bed_outlined;
    }
  }

  Color _colorForCategory(TipCategory category) {
    switch (category) {
      case TipCategory.dailyHabits:
        return AppColors.warmAmber;
      case TipCategory.nightRoutine:
        return AppColors.lavender;
      case TipCategory.relaxation:
        return AppColors.calmTeal;
      case TipCategory.sleepEnvironment:
        return AppColors.softRose;
    }
  }

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryProvider>();
    final routine = context.watch<RoutineProvider>();
    final notifications = context.watch<NotificationProvider>();
    final tipsProvider = context.watch<TipsProvider>();

    final allTips = tipsProvider.getTips(
      entries: diary.entries,
      routineItems: routine.items,
      targetDurationMinutes: routine.targetSleepDurationMinutes,
      screenTimeSettings: notifications.settings,
    );

    final filtered = _selectedCategory == null
        ? allTips
        : allTips.where((t) => t.category == _selectedCategory).toList();
    final personalizedCount = allTips.where((t) => t.isPersonalized).length;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Healthy Sleep Tips')),
      body: StarfieldBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SanctuaryCard(
                      gradient: AppColors.heroCardGradient,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.moonlightGold
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.moonlightGold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              personalizedCount > 0
                                  ? '$personalizedCount tip${personalizedCount == 1 ? '' : 's'} prioritised from your Sleep Diary and bedtime routine.'
                                  : 'Keep logging your Sleep Diary and completing your routine to unlock tailored guidance.',
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All'),
                              selected: _selectedCategory == null,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = null),
                            ),
                          ),
                          ...TipCategory.values.map(
                            (category) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category.label),
                                selected: _selectedCategory == category,
                                onSelected: (_) => setState(
                                  () => _selectedCategory = category,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final tip = filtered[index];
                  final accent = _colorForCategory(tip.category);

                  return SanctuaryCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: tip.isPersonalized
                        ? accent.withValues(alpha: 0.55)
                        : AppColors.borderSubtle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconForCategory(tip.category),
                                color: accent,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tip.category.label.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    tip.title,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: tip.isBookmarked
                                  ? 'Remove bookmark'
                                  : 'Save tip',
                              onPressed: () =>
                                  tipsProvider.toggleBookmark(tip.id),
                              icon: Icon(
                                tip.isBookmarked
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_outline_rounded,
                                color: tip.isBookmarked
                                    ? AppColors.moonlightGold
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        if (tip.isPersonalized) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 14,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'For you: ${tip.personalizedReason}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          tip.description,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.nightVoid.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: AppColors.sereneGreen,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tip.actionableStep,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
