import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/sleep_sound.dart';
import '../../providers/sound_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';

class SleepSoundsScreen extends StatelessWidget {
  const SleepSoundsScreen({super.key});

  IconData _iconForKey(String key) {
    switch (key) {
      case 'rain':
        return Icons.water_drop_rounded;
      case 'ocean':
        return Icons.waves_rounded;
      case 'forest':
        return Icons.forest_rounded;
      case 'noise':
        return Icons.graphic_eq_rounded;
      case 'music':
        return Icons.music_note_rounded;
      default:
        return Icons.spatial_audio_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sounds = context.watch<SoundProvider>();
    final active = sounds.activeSound;

    return StarfieldBackground(
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sleep Sounds',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Calming offline soundscapes synthesized for peaceful rest.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  if (sounds.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.softRose.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.softRose.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.softRose,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              sounds.errorMessage!,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          IconButton(
                            onPressed: sounds.clearError,
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // Now Playing & Controls panel
                  SanctuaryCard(
                    gradient: AppColors.heroCardGradient,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: (active != null
                                        ? Color(active.primaryColorHex)
                                        : AppColors.royalPurple)
                                    .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(15),
                                border:
                                    Border.all(color: AppColors.borderSubtle),
                              ),
                              child: Icon(
                                active != null
                                    ? _iconForKey(active.iconKey)
                                    : Icons.bedtime_rounded,
                                color: AppColors.paleLavender,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    active?.title ?? 'Select a Soundscape',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    sounds.isPlaying
                                        ? (sounds.hasTimerActive
                                            ? 'Playing · stops in ${sounds.formattedRemainingTimer}'
                                            : 'Playing · looping gently')
                                        : sounds.isPaused
                                            ? 'Paused'
                                            : 'Tap any sound below to begin',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Transport buttons: Play/Pause + Stop
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: active == null
                                    ? () => sounds.togglePlaySound(
                                          SleepSound.catalog.first,
                                        )
                                    : () => sounds.togglePlaySound(active),
                                icon: Icon(
                                  sounds.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                label: Text(
                                  sounds.isPlaying
                                      ? 'Pause'
                                      : sounds.isPaused
                                          ? 'Resume'
                                          : 'Play Rain',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: sounds.status == PlaybackStatus.stopped
                                  ? null
                                  : sounds.stop,
                              icon: const Icon(Icons.stop_rounded),
                              label: const Text('Stop'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Volume slider
                        Row(
                          children: [
                            Icon(
                              sounds.volume == 0
                                  ? Icons.volume_off_rounded
                                  : sounds.volume < 0.5
                                      ? Icons.volume_down_rounded
                                      : Icons.volume_up_rounded,
                              color: AppColors.lavender,
                              size: 20,
                            ),
                            Expanded(
                              child: Slider(
                                value: sounds.volume,
                                onChanged: sounds.setVolume,
                              ),
                            ),
                            SizedBox(
                              width: 38,
                              child: Text(
                                '${(sounds.volume * 100).round()}%',
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Sleep timer selector
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 17,
                              color: AppColors.lavender,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Sleep Timer',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (sounds.hasTimerActive) ...[
                              const Spacer(),
                              Text(
                                sounds.formattedRemainingTimer,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.calmTeal,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: SoundProvider.timerOptionsMinutes
                              .map((minutes) {
                            final selected =
                                sounds.selectedTimerMinutes == minutes;
                            return ChoiceChip(
                              label: Text(
                                minutes == 0 ? 'Off' : '${minutes}m',
                              ),
                              selected: selected,
                              onSelected: (_) => sounds.setSleepTimer(minutes),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Sound Library',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
              itemCount: SleepSound.catalog.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = SleepSound.catalog[index];
                final isCurrent = active?.id == item.id;
                final isThisPlaying = isCurrent && sounds.isPlaying;

                return SanctuaryCard(
                  onTap: () => sounds.togglePlaySound(item),
                  padding: const EdgeInsets.all(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(item.primaryColorHex).withValues(
                        alpha: isCurrent ? 0.58 : 0.34,
                      ),
                      Color(item.secondaryColorHex).withValues(alpha: 0.72),
                    ],
                  ),
                  borderColor: isCurrent
                      ? AppColors.lavender
                      : AppColors.borderSubtle,
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Icon(
                          _iconForKey(item.iconKey),
                          color: isCurrent
                              ? AppColors.moonlightGold
                              : AppColors.paleLavender,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.category,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.paleLavender,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isThisPlaying
                              ? AppColors.lavender
                              : Colors.white.withValues(alpha: 0.14),
                        ),
                        child: Icon(
                          isThisPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: isThisPlaying
                              ? AppColors.nightVoid
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Text(
                  'All sound files are bundled royalty-free procedural audio assets that play offline inside SleepSanctuary.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
