import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/sleep_entry.dart';
import '../../providers/diary_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';
import 'sleep_entry_form_screen.dart';

class SleepDiaryScreen extends StatelessWidget {
  const SleepDiaryScreen({super.key});

  Future<void> _openForm(BuildContext context, {SleepEntry? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SleepEntryFormScreen(existingEntry: existing),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Sleep diary entry saved.'
                : 'Sleep diary entry updated.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, SleepEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Diary Entry?'),
        content: Text(
          'Remove your entry for ${DateFormat('MMM d, yyyy').format(entry.date)}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softRose,
              foregroundColor: AppColors.nightVoid,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && entry.id != null && context.mounted) {
      await context.read<DiaryProvider>().deleteEntry(entry.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Diary entry deleted.')),
        );
      }
    }
  }

  Color _moodColor(String mood) {
    switch (mood) {
      case 'Refreshed':
        return AppColors.sereneGreen;
      case 'Calm':
        return AppColors.calmTeal;
      case 'Tired':
        return AppColors.warmAmber;
      case 'Restless':
      case 'Anxious':
        return AppColors.softRose;
      default:
        return AppColors.lavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryProvider>();
    final entries = diary.entries;

    return StarfieldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(context),
          backgroundColor: AppColors.lavender,
          foregroundColor: AppColors.nightVoid,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Log Sleep',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          child: diary.isLoading
              ? const Center(child: CircularProgressIndicator())
              : entries.isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sleep Diary',
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Record each night to understand your real sleep habits.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: EmptyStateView(
                            title: 'Your diary is quiet tonight',
                            message:
                                'Add your first sleep record to track duration, quality, mood, and awakenings locally in SQLite.',
                            actionLabel: 'Add First Entry',
                            onAction: () => _openForm(context),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
                      itemCount: entries.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sleep Diary',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${entries.length} ${entries.length == 1 ? 'night' : 'nights'} recorded locally on your device.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          );
                        }

                        final entry = entries[index - 1];
                        final moodTint = _moodColor(entry.mood);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SanctuaryCard(
                            onTap: () => _openForm(context, existing: entry),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            DateFormat('EEE, MMM d, yyyy')
                                                .format(entry.date),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${entry.formattedBedtime} → ${entry.formattedWakeTime}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.royalPurple
                                            .withValues(alpha: 0.45),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.lavender
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Text(
                                        entry.formattedDuration,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          color: AppColors.paleLavender,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    // Quality stars
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: List.generate(5, (i) {
                                        return Icon(
                                          i < entry.qualityRating
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 18,
                                          color: i < entry.qualityRating
                                              ? AppColors.moonlightGold
                                              : AppColors.textMuted,
                                        );
                                      }),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: moodTint.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        entry.mood,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: moodTint,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${entry.nightAwakenings} ${entry.nightAwakenings == 1 ? 'awakening' : 'awakenings'}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                if (entry.notes.trim().isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    entry.notes.trim(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () =>
                                          _openForm(context, existing: entry),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 17,
                                      ),
                                      label: const Text('Edit'),
                                    ),
                                    TextButton.icon(
                                      onPressed: () =>
                                          _confirmDelete(context, entry),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.softRose,
                                      ),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 17,
                                      ),
                                      label: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}
