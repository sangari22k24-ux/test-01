import 'package:flutter/foundation.dart';

import '../models/routine_item.dart';
import '../models/sleep_entry.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';

class RoutineProvider extends ChangeNotifier {
  int _bedtimeHour = 22;
  int _bedtimeMinute = 30;
  int _wakeHour = 6;
  int _wakeMinute = 30;
  List<RoutineItem> _items = [];
  bool _isLoading = false;

  int get bedtimeHour => _bedtimeHour;
  int get bedtimeMinute => _bedtimeMinute;
  int get wakeHour => _wakeHour;
  int get wakeMinute => _wakeMinute;
  List<RoutineItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  int get targetSleepDurationMinutes => SleepEntry.calculateDurationMinutes(
        bedtimeHour: _bedtimeHour,
        bedtimeMinute: _bedtimeMinute,
        wakeHour: _wakeHour,
        wakeMinute: _wakeMinute,
      );

  String get formattedBedtime =>
      SleepEntry.formatClock(_bedtimeHour, _bedtimeMinute);
  String get formattedWakeTime => SleepEntry.formatClock(_wakeHour, _wakeMinute);
  String get formattedTargetDuration =>
      SleepEntry.formatDuration(targetSleepDurationMinutes);

  List<RoutineItem> get enabledItems =>
      _items.where((item) => item.isEnabled).toList();

  int get completedTodayCount =>
      enabledItems.where((item) => item.isCompletedToday).length;

  double get completionProgress {
    final enabled = enabledItems;
    if (enabled.isEmpty) return 0;
    return completedTodayCount / enabled.length;
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final schedule = await PreferencesService.instance.getSchedule();
      _bedtimeHour = schedule.bedHour;
      _bedtimeMinute = schedule.bedMinute;
      _wakeHour = schedule.wakeHour;
      _wakeMinute = schedule.wakeMinute;

      _items = await DatabaseService.instance.getRoutineItemsForDate(
        _todayKey(),
      );
      _sortItems();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateSchedule({
    required int bedtimeHour,
    required int bedtimeMinute,
    required int wakeHour,
    required int wakeMinute,
  }) async {
    _bedtimeHour = bedtimeHour;
    _bedtimeMinute = bedtimeMinute;
    _wakeHour = wakeHour;
    _wakeMinute = wakeMinute;
    notifyListeners();

    await PreferencesService.instance.saveSchedule(
      bedHour: bedtimeHour,
      bedMinute: bedtimeMinute,
      wakeHour: wakeHour,
      wakeMinute: wakeMinute,
    );
    await resyncReminders();
  }

  Future<void> toggleCompleted(String itemId) async {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    final current = _items[idx];
    final nextValue = !current.isCompletedToday;
    _items[idx] = current.copyWith(isCompletedToday: nextValue);
    notifyListeners();

    await DatabaseService.instance.setRoutineCompletion(
      dateKey: _todayKey(),
      itemId: itemId,
      completed: nextValue,
    );
  }

  Future<void> toggleEnabled(String itemId) async {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    final updated = _items[idx].copyWith(isEnabled: !_items[idx].isEnabled);
    _items[idx] = updated;
    notifyListeners();

    await DatabaseService.instance.upsertRoutineItem(updated);
    await resyncReminders();
  }

  Future<void> toggleReminder(String itemId) async {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;
    final updated =
        _items[idx].copyWith(reminderEnabled: !_items[idx].reminderEnabled);
    _items[idx] = updated;
    notifyListeners();

    await DatabaseService.instance.upsertRoutineItem(updated);
    await NotificationService.instance.scheduleRoutineReminder(
      item: updated,
      bedtimeHour: _bedtimeHour,
      bedtimeMinute: _bedtimeMinute,
    );
  }

  Future<void> addCustomItem({
    required String title,
    required String subtitle,
    required int minutesBeforeBedtime,
    required int durationMinutes,
  }) async {
    final item = RoutineItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty
          ? 'Personal wind-down step'
          : subtitle.trim(),
      minutesBeforeBedtime: minutesBeforeBedtime,
      durationMinutes: durationMinutes,
      iconKey: 'sparkle',
      isEnabled: true,
      reminderEnabled: false,
      isCustom: true,
    );
    _items.add(item);
    _sortItems();
    notifyListeners();
    await DatabaseService.instance.upsertRoutineItem(item);
  }

  Future<void> deleteCustomItem(String itemId) async {
    final item = _items.where((i) => i.id == itemId).firstOrNull;
    if (item == null || !item.isCustom) return;
    _items.removeWhere((i) => i.id == itemId);
    notifyListeners();
    await NotificationService.instance.cancelRoutineReminder(itemId);
    await DatabaseService.instance.deleteRoutineItem(itemId);
  }

  Future<void> resyncReminders() async {
    for (final item in _items) {
      await NotificationService.instance.scheduleRoutineReminder(
        item: item,
        bedtimeHour: _bedtimeHour,
        bedtimeMinute: _bedtimeMinute,
      );
    }
  }

  void _sortItems() {
    _items.sort((a, b) {
      final cmp = b.minutesBeforeBedtime.compareTo(a.minutesBeforeBedtime);
      if (cmp != 0) return cmp;
      return a.title.compareTo(b.title);
    });
  }
}
