import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/screen_time_settings.dart';
import '../../providers/notification_provider.dart';
import '../../providers/routine_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';

class ScreenTimeScreen extends StatelessWidget {
  const ScreenTimeScreen({super.key});

  Future<void> _pickCustomTime(BuildContext context) async {
    final notifier = context.read<NotificationProvider>();
    final routine = context.read<RoutineProvider>();
    final s = notifier.settings;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.customHour, minute: s.customMinute),
    );
    if (picked == null) return;
    await notifier.updateSettings(
      s.copyWith(
        useCustomTime: true,
        customHour: picked.hour,
        customMinute: picked.minute,
      ),
      bedtimeHour: routine.bedtimeHour,
      bedtimeMinute: routine.bedtimeMinute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<NotificationProvider>();
    final routine = context.watch<RoutineProvider>();
    final settings = notifier.settings;

    final scheduledLabel = settings.formattedReminderTime(
      bedtimeHour: routine.bedtimeHour,
      bedtimeMinute: routine.bedtimeMinute,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Screen Time Reminder')),
      body: StarfieldBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Honest scope notice
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.deepPurple.withValues(alpha: 0.38),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.lavender.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.lavender,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'SleepSanctuary sends gentle local reminder notifications to help reduce late-night screen use. It does not automatically block or lock other applications unless supported by your device’s permissions or Digital Wellbeing controls.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Master Toggle Hero Card
                SanctuaryCard(
                  gradient: AppColors.heroCardGradient,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.royalPurple
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.phonelink_erase_rounded,
                              color: AppColors.paleLavender,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Bedtime Screen Reminder',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  settings.enabled
                                      ? 'Scheduled for $scheduledLabel'
                                      : 'Currently disabled',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: settings.enabled
                                        ? AppColors.calmTeal
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: settings.enabled,
                            onChanged: (value) async {
                              if (value) {
                                await notifier.requestPermission();
                              }
                              await notifier.updateSettings(
                                settings.copyWith(enabled: value),
                                bedtimeHour: routine.bedtimeHour,
                                bedtimeMinute: routine.bedtimeMinute,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            notifier.notificationsGranted
                                ? Icons.check_circle_rounded
                                : Icons.notifications_paused_outlined,
                            size: 16,
                            color: notifier.notificationsGranted
                                ? AppColors.sereneGreen
                                : AppColors.warmAmber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              notifier.notificationsGranted
                                  ? 'Android notification permission granted.'
                                  : 'Notification permission needed for alerts.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (!notifier.notificationsGranted)
                            TextButton(
                              onPressed: notifier.requestPermission,
                              child: const Text('Allow'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Timing Card
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reminder Time',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your current bedtime goal is ${routine.formattedBedtime}.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            ScreenTimeSettings.leadTimeOptions.map((mins) {
                          final selected = !settings.useCustomTime &&
                              settings.leadMinutesBeforeBedtime == mins;
                          return ChoiceChip(
                            label: Text('$mins min before'),
                            selected: selected,
                            onSelected: (_) => notifier.updateSettings(
                              settings.copyWith(
                                useCustomTime: false,
                                leadMinutesBeforeBedtime: mins,
                              ),
                              bedtimeHour: routine.bedtimeHour,
                              bedtimeMinute: routine.bedtimeMinute,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _pickCustomTime(context),
                        icon: const Icon(Icons.access_time_rounded),
                        label: Text(
                          settings.useCustomTime
                              ? 'Custom time: $scheduledLabel'
                              : 'Set a custom reminder time',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Repeat every night',
                          style: TextStyle(fontSize: 14.5),
                        ),
                        subtitle: const Text(
                          'Deliver this reminder daily at the scheduled time',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: settings.repeatDaily,
                        onChanged: (value) => notifier.updateSettings(
                          settings.copyWith(repeatDaily: value),
                          bedtimeHour: routine.bedtimeHour,
                          bedtimeMinute: routine.bedtimeMinute,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Message selection card
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Encouraging Reminder Message',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(
                        ScreenTimeSettings.encouragingMessages.length,
                        (index) {
                          final msg =
                              ScreenTimeSettings.encouragingMessages[index];
                          final selected = settings.messageIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => notifier.updateSettings(
                                settings.copyWith(messageIndex: index),
                                bedtimeHour: routine.bedtimeHour,
                                bedtimeMinute: routine.bedtimeMinute,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.royalPurple
                                          .withValues(alpha: 0.35)
                                      : AppColors.nightVoid
                                          .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.lavender
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 18,
                                      color: selected
                                          ? AppColors.lavender
                                          : AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        msg,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: () async {
                    await notifier.sendTestNotification();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            kIsWeb
                                ? 'Reminder preview: "${settings.activeMessage}" (OS alerts run on Android.)'
                                : 'Test reminder notification sent.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Send Test Notification'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
