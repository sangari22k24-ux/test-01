import 'package:flutter/foundation.dart';

import '../models/routine_item.dart';
import '../models/screen_time_settings.dart';
import '../models/sleep_entry.dart';
import '../models/sleep_tip.dart';
import '../services/database_service.dart';
import '../services/tips_engine_service.dart';

class TipsProvider extends ChangeNotifier {
  Set<String> _bookmarkedIds = {};
  bool _isLoaded = false;

  Set<String> get bookmarkedIds => Set.unmodifiable(_bookmarkedIds);
  bool get isLoaded => _isLoaded;

  Future<void> loadBookmarks() async {
    _bookmarkedIds = await DatabaseService.instance.getBookmarkedTipIds();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleBookmark(String tipId) async {
    final willBookmark = !_bookmarkedIds.contains(tipId);
    if (willBookmark) {
      _bookmarkedIds.add(tipId);
    } else {
      _bookmarkedIds.remove(tipId);
    }
    notifyListeners();
    await DatabaseService.instance.setTipBookmarked(tipId, willBookmark);
  }

  List<SleepTip> getTips({
    required List<SleepEntry> entries,
    required List<RoutineItem> routineItems,
    required int targetDurationMinutes,
    required ScreenTimeSettings screenTimeSettings,
  }) {
    return TipsEngineService.generatePersonalizedTips(
      entries: entries,
      routineItems: routineItems,
      targetDurationMinutes: targetDurationMinutes,
      screenTimeSettings: screenTimeSettings,
      bookmarkedIds: _bookmarkedIds,
    );
  }
}
