import 'package:shared_preferences/shared_preferences.dart';

import '../models/screen_time_settings.dart';

class PreferencesService {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  static const _keyCurrentUserId = 'current_user_id';
  static const _keyBedtimeHour = 'bedtime_hour';
  static const _keyBedtimeMinute = 'bedtime_minute';
  static const _keyWakeHour = 'wake_hour';
  static const _keyWakeMinute = 'wake_minute';
  static const _keyScreenEnabled = 'screen_reminder_enabled';
  static const _keyScreenLeadMinutes = 'screen_reminder_lead_minutes';
  static const _keyScreenUseCustom = 'screen_reminder_use_custom';
  static const _keyScreenCustomHour = 'screen_reminder_custom_hour';
  static const _keyScreenCustomMinute = 'screen_reminder_custom_minute';
  static const _keyScreenRepeatDaily = 'screen_reminder_repeat_daily';
  static const _keyScreenMessageIndex = 'screen_reminder_message_index';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<int?> getCurrentUserId() async {
    final p = await _prefs;
    return p.getInt(_keyCurrentUserId);
  }

  Future<void> setCurrentUserId(int? id) async {
    final p = await _prefs;
    if (id == null) {
      await p.remove(_keyCurrentUserId);
    } else {
      await p.setInt(_keyCurrentUserId, id);
    }
  }

  Future<({int bedHour, int bedMinute, int wakeHour, int wakeMinute})>
      getSchedule() async {
    final p = await _prefs;
    return (
      bedHour: p.getInt(_keyBedtimeHour) ?? 22,
      bedMinute: p.getInt(_keyBedtimeMinute) ?? 30,
      wakeHour: p.getInt(_keyWakeHour) ?? 6,
      wakeMinute: p.getInt(_keyWakeMinute) ?? 30,
    );
  }

  Future<void> saveSchedule({
    required int bedHour,
    required int bedMinute,
    required int wakeHour,
    required int wakeMinute,
  }) async {
    final p = await _prefs;
    await p.setInt(_keyBedtimeHour, bedHour);
    await p.setInt(_keyBedtimeMinute, bedMinute);
    await p.setInt(_keyWakeHour, wakeHour);
    await p.setInt(_keyWakeMinute, wakeMinute);
  }

  Future<ScreenTimeSettings> getScreenTimeSettings() async {
    final p = await _prefs;
    return ScreenTimeSettings(
      enabled: p.getBool(_keyScreenEnabled) ?? true,
      leadMinutesBeforeBedtime: p.getInt(_keyScreenLeadMinutes) ?? 60,
      useCustomTime: p.getBool(_keyScreenUseCustom) ?? false,
      customHour: p.getInt(_keyScreenCustomHour) ?? 21,
      customMinute: p.getInt(_keyScreenCustomMinute) ?? 30,
      repeatDaily: p.getBool(_keyScreenRepeatDaily) ?? true,
      messageIndex: p.getInt(_keyScreenMessageIndex) ?? 0,
    );
  }

  Future<void> saveScreenTimeSettings(ScreenTimeSettings settings) async {
    final p = await _prefs;
    await p.setBool(_keyScreenEnabled, settings.enabled);
    await p.setInt(_keyScreenLeadMinutes, settings.leadMinutesBeforeBedtime);
    await p.setBool(_keyScreenUseCustom, settings.useCustomTime);
    await p.setInt(_keyScreenCustomHour, settings.customHour);
    await p.setInt(_keyScreenCustomMinute, settings.customMinute);
    await p.setBool(_keyScreenRepeatDaily, settings.repeatDaily);
    await p.setInt(_keyScreenMessageIndex, settings.messageIndex);
  }
}
