import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BreathingExerciseDialog extends StatefulWidget {
  const BreathingExerciseDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const BreathingExerciseDialog(),
    );
  }

  @override
  State<BreathingExerciseDialog> createState() =>
      _BreathingExerciseDialogState();
}

class _BreathingExerciseDialogState extends State<BreathingExerciseDialog> {
  static const List<({String label, int seconds, double scale})> _phases = [
    (label: 'Inhale', seconds: 4, scale: 1.0),
    (label: 'Hold', seconds: 7, scale: 1.0),
    (label: 'Exhale', seconds: 8, scale: 0.58),
  ];

  Timer? _timer;
  bool _running = false;
  int _phaseIndex = 0;
  int _remaining = _phases[0].seconds;
  int _completedCycles = 0;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 1) {
          _remaining--;
        } else {
          final nextIndex = (_phaseIndex + 1) % _phases.length;
          if (nextIndex == 0) _completedCycles++;
          _phaseIndex = nextIndex;
          _remaining = _phases[_phaseIndex].seconds;
        }
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _phaseIndex = 0;
      _remaining = _phases[0].seconds;
      _completedCycles = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = _phases[_phaseIndex];
    final targetScale = _running ? phase.scale : 0.7;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '4-7-8 Breathing',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Breathe in quietly through your nose, hold gently, and exhale slowly to relax your body.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 170,
              height: 170,
              child: Center(
                child: AnimatedContainer(
                  duration: Duration(seconds: _running ? phase.seconds : 1),
                  curve: Curves.easeInOut,
                  width: 160 * targetScale,
                  height: 160 * targetScale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.lavender.withValues(alpha: 0.78),
                        AppColors.royalPurple.withValues(alpha: 0.42),
                        AppColors.deepPurple.withValues(alpha: 0.15),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.paleLavender.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _running ? phase.label : 'Ready',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (_running)
                          Text(
                            '${_remaining}s',
                            style: const TextStyle(
                              color: AppColors.paleLavender,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cycles completed: $_completedCycles',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Reset'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _toggle,
                  icon: Icon(
                    _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(_running ? 'Pause' : 'Start'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
