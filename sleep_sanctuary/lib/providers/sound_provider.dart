import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/sleep_sound.dart';
import '../services/audio_service.dart';

enum PlaybackStatus { stopped, playing, paused }

class SoundProvider extends ChangeNotifier {
  final AudioService _audio = AudioService.instance;

  SleepSound? _activeSound;
  PlaybackStatus _status = PlaybackStatus.stopped;
  double _volume = 0.7;
  int _selectedTimerMinutes = 0; // 0 = Off
  int _remainingSeconds = 0;
  Timer? _sleepTimer;
  String? _errorMessage;

  static const List<int> timerOptionsMinutes = [0, 15, 30, 45, 60, 90];

  SleepSound? get activeSound => _activeSound;
  PlaybackStatus get status => _status;
  bool get isPlaying => _status == PlaybackStatus.playing;
  bool get isPaused => _status == PlaybackStatus.paused;
  double get volume => _volume;
  int get selectedTimerMinutes => _selectedTimerMinutes;
  int get remainingSeconds => _remainingSeconds;
  bool get hasTimerActive => _remainingSeconds > 0;
  String? get errorMessage => _errorMessage;

  String get formattedRemainingTimer {
    final total = _remainingSeconds;
    final mins = total ~/ 60;
    final secs = total % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> togglePlaySound(SleepSound sound) async {
    _errorMessage = null;
    try {
      if (_activeSound?.id == sound.id) {
        if (_status == PlaybackStatus.playing) {
          await pause();
        } else if (_status == PlaybackStatus.paused) {
          await resume();
        } else {
          await _startSound(sound);
        }
      } else {
        await _startSound(sound);
      }
    } catch (_) {
      _errorMessage =
          'Could not play "${sound.title}". Please ensure audio is enabled on your device.';
      _status = PlaybackStatus.stopped;
      notifyListeners();
    }
  }

  Future<void> _startSound(SleepSound sound) async {
    _activeSound = sound;
    _status = PlaybackStatus.playing;
    notifyListeners();

    await _audio.playAsset(sound.assetPath, volume: _volume);
    if (_selectedTimerMinutes > 0 && _remainingSeconds == 0) {
      _startTimer(_selectedTimerMinutes);
    }
  }

  Future<void> pause() async {
    await _audio.pause();
    _status = PlaybackStatus.paused;
    _sleepTimer?.cancel();
    notifyListeners();
  }

  Future<void> resume() async {
    if (_activeSound == null) return;
    await _audio.resume();
    _status = PlaybackStatus.playing;
    if (_remainingSeconds > 0) {
      _resumeCountdown();
    }
    notifyListeners();
  }

  Future<void> stop() async {
    _sleepTimer?.cancel();
    await _audio.stop();
    _status = PlaybackStatus.stopped;
    _remainingSeconds = 0;
    notifyListeners();
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    await _audio.setVolume(_volume);
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    _selectedTimerMinutes = minutes;
    _sleepTimer?.cancel();
    if (minutes <= 0) {
      _remainingSeconds = 0;
    } else if (_status == PlaybackStatus.playing) {
      _startTimer(minutes);
    } else {
      _remainingSeconds = minutes * 60;
    }
    notifyListeners();
  }

  void _startTimer(int minutes) {
    _sleepTimer?.cancel();
    _remainingSeconds = minutes * 60;
    _resumeCountdown();
  }

  void _resumeCountdown() {
    _sleepTimer?.cancel();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (_status != PlaybackStatus.playing) return;
      if (_remainingSeconds <= 1) {
        _sleepTimer?.cancel();
        _remainingSeconds = 0;
        await stop();
      } else {
        _remainingSeconds--;
        notifyListeners();
      }
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    super.dispose();
  }
}
