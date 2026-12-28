import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/routine_item.dart';
import '../../providers/notification_provider.dart';
import '../../providers/routine_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/breathing_exercise_dialog.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  IconData _iconForKey(String key) {
    switch (key) {
      case 'phone_off':
        return Icons.phonelink_erase_rounded;
      case 'light':
        return Icons.wb_twilight_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'meditation':
        return Icons.self_improvement_rounded;
      case 'breathing':
        return Icons.air_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  Future<void> _pickBedtime(BuildContext context) async {
    final routine = context.read<RoutineProvider>();
    final notifications = context.read<NotificationProvider>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: routine.bedtimeHour,
        minute: routine.bedtimeMinute,
      ),
    );
    if (picked == null) return;
    await routine.updateSchedule(
      bedtimeHour: picked.hour,
      bedtimeMinute: picked.minute,
      wakeHour: routine.wakeHour,
      wakeMinute: routine.wakeMinute,
    );
    await notifications.syncWithBedtime(
      bedtimeHour: picked.hour,
      bedtimeMinute: picked.minute,
    );
  }

  Future<void> _pickWakeTime(BuildContext context) async {
    final routine = context.read<RoutineProvider>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: routine.wakeHour,
        minute: routine.wakeMinute,
      ),
    );
    if (picked == null) return;
    await routine.updateSchedule(
      bedtimeHour: routine.bedtimeHour,
      bedtimeMinute: routine.bedtimeMinute,
      wakeHour: picked.hour,
      wakeMinute: picked.minute,
    );
  }

  Future<void> _showAddActivityDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    int minsBefore = 30;
    int duration = 10;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Add Wind-Down Step'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Activity Title',
                    hintText: 'e.g., Chamomile Tea, Stretching',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'Short calming note',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Starts $minsBefore min before bedtime',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                Slider(
                  min: 5,
                  max: 120,
                  divisions: 23,
                  value: minsBefore.toDouble(),
                  onChanged: (v) =>
                      setModalState(() => minsBefore = v.round()),
                ),
                Text(
                  'Duration: $duration min',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                Slider(
                  min: 5,
                  max: 60,
                  divisions: 11,
                  value: duration.toDouble(),
                  onChanged: (v) => setModalState(() => duration = v.round()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<RoutineProvider>().addCustomItem(
            title: titleCtrl.text,
            subtitle: descCtrl.text,
            minutesBeforeBedtime: minsBefore,
            durationMinutes: duration,
          );
    }
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routine = context.watch<RoutineProvider>();
    final items = routine.items;

    return StarfieldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddActivityDialog(context),
          backgroundColor: AppColors.lavender,
          foregroundColor: AppColors.nightVoid,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Step',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bedtime Routine',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personalise your evening wind-down schedule and check off steps nightly.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),

                    // Schedule Card
                    SanctuaryCard(
                      gradient: AppColors.heroCardGradient,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _ScheduleButton(
                                  icon: Icons.bedtime_rounded,
                                  label: 'Preferred Bedtime',
                                  value: routine.formattedBedtime,
                                  onTap: () => _pickBedtime(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ScheduleButton(
                                  icon: Icons.wb_sunny_outlined,
                                  label: 'Wake-up Time',
                                  value: routine.formattedWakeTime,
                                  onTap: () => _pickWakeTime(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: routine.completionProgress,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.12),
                              color: AppColors.calmTeal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Target sleep: ${routine.formattedTargetDuration}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '${routine.completedTodayCount} / ${routine.enabledItems.length} completed today',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.calmTeal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Interactive breathing quick launcher
                    SanctuaryCard(
                      onTap: () => BreathingExerciseDialog.show(context),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      color: AppColors.deepPurple.withValues(alpha: 0.48),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.air_rounded,
                            color: AppColors.calmTeal,
                            size: 24,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Guided 4-7-8 Breathing',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Tap to launch the calming visual breath pacer',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.play_circle_outline_rounded,
                            color: AppColors.lavender,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Wind-Down Checklist',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _RoutineItemCard(
                    item: item,
                    scheduledLabel: item.formattedScheduledTime(
                      bedtimeHour: routine.bedtimeHour,
                      bedtimeMinute: routine.bedtimeMinute,
                    ),
                    icon: _iconForKey(item.iconKey),
                    onToggleComplete: () => routine.toggleCompleted(item.id),
                    onToggleReminder: () async {
                      await context
                          .read<NotificationProvider>()
                          .requestPermission();
                      await routine.toggleReminder(item.id);
                    },
                    onToggleEnabled: () => routine.toggleEnabled(item.id),
                    onDelete: item.isCustom
                        ? () => routine.deleteCustomItem(item.id)
                        : null,
                    onTapBody: item.id == 'breathing'
                        ? () => BreathingExerciseDialog.show(context)
                        : null,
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

class _ScheduleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ScheduleButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.nightVoid.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: AppColors.lavender),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutineItemCard extends StatelessWidget {
  final RoutineItem item;
  final String scheduledLabel;
  final IconData icon;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleReminder;
  final VoidCallback onToggleEnabled;
  final VoidCallback? onDelete;
  final VoidCallback? onTapBody;

  const _RoutineItemCard({
    required this.item,
    required this.scheduledLabel,
    required this.icon,
    required this.onToggleComplete,
    required this.onToggleReminder,
    required this.onToggleEnabled,
    this.onDelete,
    this.onTapBody,
  });

  @override
  Widget build(BuildContext context) {
    final dimmed = !item.isEnabled;
    return Opacity(
      opacity: dimmed ? 0.56 : 1.0,
      child: SanctuaryCard(
        padding: const EdgeInsets.fromLTRB(12, 14, 14, 12),
        borderColor: item.isCompletedToday && item.isEnabled
            ? AppColors.calmTeal.withValues(alpha: 0.55)
            : AppColors.borderSubtle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: item.isCompletedToday,
                  onChanged: item.isEnabled ? (_) => onToggleComplete() : null,
                  activeColor: AppColors.calmTeal,
                  checkColor: AppColors.nightVoid,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onTapBody ??
                        (item.isEnabled ? onToggleComplete : null),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, size: 17, color: AppColors.lavender),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                    decoration: item.isCompletedToday
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.deepPurple
                                      .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  scheduledLabel,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.paleLavender,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.subtitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${item.durationMinutes} min',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: item.isEnabled ? onToggleReminder : null,
                  style: TextButton.styleFrom(
                    foregroundColor: item.reminderEnabled
                        ? AppColors.moonlightGold
                        : AppColors.textMuted,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: Icon(
                    item.reminderEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    size: 16,
                  ),
                  label: Text(
                    item.reminderEnabled ? 'Reminder On' : 'Remind',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: onToggleEnabled,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    item.isEnabled ? 'Hide' : 'Enable',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Remove step',
                    onPressed: onDelete,
                    iconSize: 18,
                    color: AppColors.softRose,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
