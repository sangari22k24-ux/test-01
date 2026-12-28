import 'package:flutter/foundation.dart';

import '../models/sleep_entry.dart';
import '../services/database_service.dart';
import '../services/sleep_analysis_service.dart';

class DiaryProvider extends ChangeNotifier {
  List<SleepEntry> _entries = [];
  bool _isLoading = false;

  List<SleepEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;

  SleepEntry? get latestEntry => _entries.isEmpty ? null : _entries.first;

  Future<void> loadEntries() async {
    _isLoading = true;
    notifyListeners();
    try {
      _entries = await DatabaseService.instance.getAllSleepEntries();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SleepEntry> addEntry(SleepEntry entry) async {
    final saved = await DatabaseService.instance.insertSleepEntry(entry);
    _entries.add(saved);
    _sortEntries();
    notifyListeners();
    return saved;
  }

  Future<void> updateEntry(SleepEntry entry) async {
    await DatabaseService.instance.updateSleepEntry(entry);
    final idx = _entries.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      _entries[idx] = entry;
      _sortEntries();
      notifyListeners();
    }
  }

  Future<void> deleteEntry(int id) async {
    await DatabaseService.instance.deleteSleepEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  SleepAnalysisReport analyze({
    required AnalysisPeriod period,
    required int targetDurationMinutes,
  }) {
    return SleepAnalysisService.analyze(
      allEntries: _entries,
      period: period,
      targetDurationMinutes: targetDurationMinutes,
    );
  }

  void _sortEntries() {
    _entries.sort((a, b) {
      final d = b.dateKey.compareTo(a.dateKey);
      if (d != 0) return d;
      return b.createdAt.compareTo(a.createdAt);
    });
  }
}
