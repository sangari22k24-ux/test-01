import 'package:flutter/foundation.dart';

import '../models/screen_time_settings.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';

class NotificationProvider extends ChangeNotifier {
  ScreenTimeSettings _settings = const ScreenTimeSettings();
  bool _notificationsGranted = false;
  bool _isLoaded = false;

  ScreenTimeSettings get settings => _settings;
  bool get notificationsGranted => _notificationsGranted;
  bool get isLoaded => _isLoaded;

  Future<void> load({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) async {
    _settings = await PreferencesService.instance.getScreenTimeSettings();
    _notificationsGranted =
        await NotificationService.instance.areNotificationsEnabled();
    _isLoaded = true;
    notifyListeners();

    if (_settings.enabled) {
      await NotificationService.instance.scheduleScreenTimeReminder(
        settings: _settings,
        bedtimeHour: bedtimeHour,
        bedtimeMinute: bedtimeMinute,
      );
    }
  }

  Future<bool> requestPermission() async {
    final granted = await NotificationService.instance.requestPermissions();
    _notificationsGranted = granted;
    notifyListeners();
    return granted;
  }

  Future<void> updateSettings(
    ScreenTimeSettings updated, {
    required int bedtimeHour,
    required int bedtimeMinute,
  }) async {
    _settings = updated;
    notifyListeners();

    await PreferencesService.instance.saveScreenTimeSettings(updated);
    await NotificationService.instance.scheduleScreenTimeReminder(
      settings: updated,
      bedtimeHour: bedtimeHour,
      bedtimeMinute: bedtimeMinute,
    );
  }

  Future<void> syncWithBedtime({
    required int bedtimeHour,
    required int bedtimeMinute,
  }) async {
    if (_settings.enabled && !_settings.useCustomTime) {
      await NotificationService.instance.scheduleScreenTimeReminder(
        settings: _settings,
        bedtimeHour: bedtimeHour,
        bedtimeMinute: bedtimeMinute,
      );
    }
  }

  Future<void> sendTestNotification() async {
    if (!_notificationsGranted) {
      await requestPermission();
    }
    await NotificationService.instance.showTestNotification(
      message: _settings.activeMessage,
    );
  }
}
