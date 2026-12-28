import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/sleep_entry.dart';
import '../../providers/diary_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sanctuary_card.dart';
import '../../widgets/starfield_background.dart';

class SleepEntryFormScreen extends StatefulWidget {
  final SleepEntry? existingEntry;

  const SleepEntryFormScreen({super.key, this.existingEntry});

  @override
  State<SleepEntryFormScreen> createState() => _SleepEntryFormScreenState();
}

class _SleepEntryFormScreenState extends State<SleepEntryFormScreen> {
  late DateTime _selectedDate;
  late TimeOfDay _bedtime;
  late TimeOfDay _wakeTime;
  late int _qualityRating;
  late String _mood;
  late int _awakenings;
  late final TextEditingController _notesController;
  bool _saving = false;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEntry;
    if (e != null) {
      _selectedDate = e.date;
      _bedtime = TimeOfDay(hour: e.bedtimeHour, minute: e.bedtimeMinute);
      _wakeTime = TimeOfDay(hour: e.wakeHour, minute: e.wakeMinute);
      _qualityRating = e.qualityRating;
      _mood = e.mood;
      _awakenings = e.nightAwakenings;
      _notesController = TextEditingController(text: e.notes);
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
      _bedtime = const TimeOfDay(hour: 22, minute: 30);
      _wakeTime = const TimeOfDay(hour: 6, minute: 30);
      _qualityRating = 4;
      _mood = 'Calm';
      _awakenings = 0;
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  int get _durationMinutes => SleepEntry.calculateDurationMinutes(
        bedtimeHour: _bedtime.hour,
        bedtimeMinute: _bedtime.minute,
        wakeHour: _wakeTime.hour,
        wakeMinute: _wakeTime.minute,
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickBedtime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _bedtime,
    );
    if (picked != null) {
      setState(() => _bedtime = picked);
    }
  }

  Future<void> _pickWakeTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _wakeTime,
    );
    if (picked != null) {
      setState(() => _wakeTime = picked);
    }
  }

  String _qualityLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Restorative';
      default:
        return '';
    }
  }

  Future<void> _save() async {
    final duration = _durationMinutes;
    if (duration < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose bedtime and wake-up times at least 15 minutes apart.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final diary = context.read<DiaryProvider>();
      final entry = SleepEntry(
        id: widget.existingEntry?.id,
        date: _selectedDate,
        bedtimeHour: _bedtime.hour,
        bedtimeMinute: _bedtime.minute,
        wakeHour: _wakeTime.hour,
        wakeMinute: _wakeTime.minute,
        durationMinutes: duration,
        qualityRating: _qualityRating,
        mood: _mood,
        nightAwakenings: _awakenings,
        notes: _notesController.text.trim(),
        createdAt: widget.existingEntry?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await diary.updateEntry(entry);
      } else {
        await diary.addEntry(entry);
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Sleep Entry' : 'New Sleep Entry'),
      ),
      body: StarfieldBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Date Selector
                SanctuaryCard(
                  onTap: _pickDate,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.deepPurple.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today_rounded,
                          color: AppColors.lavender,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Diary Date (morning of wake-up)',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('EEEE, MMM d, yyyy')
                                  .format(_selectedDate),
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Bedtime & Wake-up pickers + calculated duration
                SanctuaryCard(
                  gradient: AppColors.heroCardGradient,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TimeTile(
                              label: 'Bedtime',
                              icon: Icons.bedtime_rounded,
                              value: SleepEntry.formatClock(
                                _bedtime.hour,
                                _bedtime.minute,
                              ),
                              onTap: _pickBedtime,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TimeTile(
                              label: 'Wake-up',
                              icon: Icons.wb_sunny_outlined,
                              value: SleepEntry.formatClock(
                                _wakeTime.hour,
                                _wakeTime.minute,
                              ),
                              onTap: _pickWakeTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 18,
                              color: AppColors.moonlightGold,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Total Sleep Duration: ${SleepEntry.formatDuration(_durationMinutes)}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.paleLavender,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Quality rating
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sleep Quality',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '$_qualityRating / 5 · ${_qualityLabel(_qualityRating)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.moonlightGold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(5, (i) {
                          final value = i + 1;
                          final active = value <= _qualityRating;
                          return IconButton(
                            onPressed: () =>
                                setState(() => _qualityRating = value),
                            iconSize: 36,
                            icon: Icon(
                              active
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: active
                                  ? AppColors.moonlightGold
                                  : AppColors.textMuted,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Mood selector
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Morning Mood',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: SleepEntry.moodOptions.map((option) {
                          final selected = _mood == option;
                          return ChoiceChip(
                            label: Text(option),
                            selected: selected,
                            onSelected: (_) => setState(() => _mood = option),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Night awakenings stepper
                SanctuaryCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Night Awakenings',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Times you woke up during the night',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: _awakenings > 0
                            ? () => setState(() => _awakenings--)
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '$_awakenings',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.paleLavender,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: _awakenings < 20
                            ? () => setState(() => _awakenings++)
                            : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Notes
                SanctuaryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notes (optional)',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _notesController,
                        maxLines: 4,
                        maxLength: 400,
                        decoration: const InputDecoration(
                          hintText:
                              'Caffeine, stress, dreams, room temperature, or what helped you relax...',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Save Button
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryButtonGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.textPrimary,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isEditing ? 'Update Diary Entry' : 'Save Diary Entry',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;
  final VoidCallback onTap;

  const _TimeTile({
    required this.label,
    required this.icon,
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
                Icon(icon, size: 16, color: AppColors.lavender),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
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
