import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/routine_item.dart';
import '../models/sleep_entry.dart';
import '../models/user_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const String _dbName = 'sleep_sanctuary.db';
  static const int _dbVersion = 1;

  // Web fallback keys (SharedPreferences -> browser localStorage)
  static const String _webUsersKey = 'ss_web_users_v1';
  static const String _webEntriesKey = 'ss_web_entries_v1';
  static const String _webRoutineKey = 'ss_web_routine_v1';
  static const String _webCompletionsKey = 'ss_web_completions_v1';
  static const String _webBookmarksKey = 'ss_web_bookmarks_v1';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sleep_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_key TEXT NOT NULL,
        bedtime_hour INTEGER NOT NULL,
        bedtime_minute INTEGER NOT NULL,
        wake_hour INTEGER NOT NULL,
        wake_minute INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        quality_rating INTEGER NOT NULL,
        mood TEXT NOT NULL,
        night_awakenings INTEGER NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_sleep_entries_date ON sleep_entries(date_key DESC)
    ''');

    await db.execute('''
      CREATE TABLE routine_items (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        minutes_before_bedtime INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        icon_key TEXT NOT NULL,
        is_enabled INTEGER NOT NULL DEFAULT 1,
        reminder_enabled INTEGER NOT NULL DEFAULT 0,
        is_custom INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE routine_completions (
        date_key TEXT NOT NULL,
        item_id TEXT NOT NULL,
        PRIMARY KEY (date_key, item_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarked_tips (
        tip_id TEXT PRIMARY KEY
      )
    ''');

    // Seed default bedtime routine checklist items (no fake diary records).
    for (final item in RoutineItem.defaultItems()) {
      await db.insert('routine_items', item.toMap());
    }
  }

  // ---- Web JSON helpers ----

  Future<List<Map<String, dynamic>>> _readWebList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> _writeWebList(String key, List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(list));
  }

  // ---- Users ----

  Future<UserModel?> findUserByEmail(String email) async {
    final target = email.trim().toLowerCase();
    if (kIsWeb) {
      final list = await _readWebList(_webUsersKey);
      final match = list
          .where((m) => (m['email'] as String).toLowerCase() == target)
          .firstOrNull;
      return match == null ? null : UserModel.fromMap(match);
    }

    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [target],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> findUserById(int id) async {
    if (kIsWeb) {
      final list = await _readWebList(_webUsersKey);
      final match = list.where((m) => m['id'] == id).firstOrNull;
      return match == null ? null : UserModel.fromMap(match);
    }

    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel> insertUser(UserModel user) async {
    if (kIsWeb) {
      final list = await _readWebList(_webUsersKey);
      final nextId = list.isEmpty
          ? 1
          : (list.map((m) => (m['id'] as int?) ?? 0).reduce((a, b) => a > b ? a : b) + 1);
      final saved = UserModel(
        id: nextId,
        name: user.name.trim(),
        email: user.email.trim().toLowerCase(),
        passwordHash: user.passwordHash,
        passwordSalt: user.passwordSalt,
        createdAt: user.createdAt,
      );
      list.add(saved.toMap());
      await _writeWebList(_webUsersKey, list);
      return saved;
    }

    final db = await database;
    final id = await db.insert('users', user.toMap());
    return UserModel(
      id: id,
      name: user.name.trim(),
      email: user.email.trim().toLowerCase(),
      passwordHash: user.passwordHash,
      passwordSalt: user.passwordSalt,
      createdAt: user.createdAt,
    );
  }

  // ---- Sleep Diary ----

  Future<List<SleepEntry>> getAllSleepEntries() async {
    if (kIsWeb) {
      final list = await _readWebList(_webEntriesKey);
      final entries = list.map(SleepEntry.fromMap).toList();
      entries.sort((a, b) {
        final d = b.dateKey.compareTo(a.dateKey);
        if (d != 0) return d;
        return b.createdAt.compareTo(a.createdAt);
      });
      return entries;
    }

    final db = await database;
    final rows = await db.query(
      'sleep_entries',
      orderBy: 'date_key DESC, created_at DESC',
    );
    return rows.map(SleepEntry.fromMap).toList();
  }

  Future<SleepEntry> insertSleepEntry(SleepEntry entry) async {
    if (kIsWeb) {
      final list = await _readWebList(_webEntriesKey);
      final nextId = list.isEmpty
          ? 1
          : (list.map((m) => (m['id'] as int?) ?? 0).reduce((a, b) => a > b ? a : b) + 1);
      final saved = entry.copyWith(id: nextId);
      list.add(saved.toMap());
      await _writeWebList(_webEntriesKey, list);
      return saved;
    }

    final db = await database;
    final id = await db.insert('sleep_entries', entry.toMap());
    return entry.copyWith(id: id);
  }

  Future<void> updateSleepEntry(SleepEntry entry) async {
    if (entry.id == null) return;
    if (kIsWeb) {
      final list = await _readWebList(_webEntriesKey);
      final idx = list.indexWhere((m) => m['id'] == entry.id);
      if (idx != -1) {
        list[idx] = entry.toMap();
        await _writeWebList(_webEntriesKey, list);
      }
      return;
    }

    final db = await database;
    await db.update(
      'sleep_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteSleepEntry(int id) async {
    if (kIsWeb) {
      final list = await _readWebList(_webEntriesKey);
      list.removeWhere((m) => m['id'] == id);
      await _writeWebList(_webEntriesKey, list);
      return;
    }

    final db = await database;
    await db.delete(
      'sleep_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---- Bedtime Routine ----

  Future<List<RoutineItem>> getRoutineItemsForDate(String dateKey) async {
    if (kIsWeb) {
      var list = await _readWebList(_webRoutineKey);
      if (list.isEmpty) {
        list = RoutineItem.defaultItems().map((i) => i.toMap()).toList();
        await _writeWebList(_webRoutineKey, list);
      }
      final completions = await _readWebList(_webCompletionsKey);
      final completedIds = completions
          .where((c) => c['date_key'] == dateKey)
          .map((c) => c['item_id'] as String)
          .toSet();
      final items = list
          .map(
            (row) => RoutineItem.fromMap(
              row,
              isCompletedToday: completedIds.contains(row['id'] as String),
            ),
          )
          .toList();
      items.sort((a, b) {
        final cmp = b.minutesBeforeBedtime.compareTo(a.minutesBeforeBedtime);
        if (cmp != 0) return cmp;
        return a.title.compareTo(b.title);
      });
      return items;
    }

    final db = await database;
    final rows = await db.query(
      'routine_items',
      orderBy: 'minutes_before_bedtime DESC, title ASC',
    );
    final completionRows = await db.query(
      'routine_completions',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    final completedIds =
        completionRows.map((r) => r['item_id'] as String).toSet();

    return rows
        .map(
          (row) => RoutineItem.fromMap(
            row,
            isCompletedToday: completedIds.contains(row['id'] as String),
          ),
        )
        .toList();
  }

  Future<void> upsertRoutineItem(RoutineItem item) async {
    if (kIsWeb) {
      final list = await _readWebList(_webRoutineKey);
      final idx = list.indexWhere((m) => m['id'] == item.id);
      if (idx == -1) {
        list.add(item.toMap());
      } else {
        list[idx] = item.toMap();
      }
      await _writeWebList(_webRoutineKey, list);
      return;
    }

    final db = await database;
    await db.insert(
      'routine_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRoutineItem(String id) async {
    if (kIsWeb) {
      final list = await _readWebList(_webRoutineKey);
      list.removeWhere((m) => m['id'] == id);
      await _writeWebList(_webRoutineKey, list);
      final completions = await _readWebList(_webCompletionsKey);
      completions.removeWhere((c) => c['item_id'] == id);
      await _writeWebList(_webCompletionsKey, completions);
      return;
    }

    final db = await database;
    await db.delete('routine_items', where: 'id = ?', whereArgs: [id]);
    await db.delete(
      'routine_completions',
      where: 'item_id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setRoutineCompletion({
    required String dateKey,
    required String itemId,
    required bool completed,
  }) async {
    if (kIsWeb) {
      final completions = await _readWebList(_webCompletionsKey);
      completions.removeWhere(
        (c) => c['date_key'] == dateKey && c['item_id'] == itemId,
      );
      if (completed) {
        completions.add({'date_key': dateKey, 'item_id': itemId});
      }
      await _writeWebList(_webCompletionsKey, completions);
      return;
    }

    final db = await database;
    if (completed) {
      await db.insert(
        'routine_completions',
        {'date_key': dateKey, 'item_id': itemId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'routine_completions',
        where: 'date_key = ? AND item_id = ?',
        whereArgs: [dateKey, itemId],
      );
    }
  }

  // ---- Bookmarked Tips ----

  Future<Set<String>> getBookmarkedTipIds() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_webBookmarksKey) ?? const []).toSet();
    }

    final db = await database;
    final rows = await db.query('bookmarked_tips');
    return rows.map((r) => r['tip_id'] as String).toSet();
  }

  Future<void> setTipBookmarked(String tipId, bool bookmarked) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final set = (prefs.getStringList(_webBookmarksKey) ?? const []).toSet();
      if (bookmarked) {
        set.add(tipId);
      } else {
        set.remove(tipId);
      }
      await prefs.setStringList(_webBookmarksKey, set.toList());
      return;
    }

    final db = await database;
    if (bookmarked) {
      await db.insert(
        'bookmarked_tips',
        {'tip_id': tipId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'bookmarked_tips',
        where: 'tip_id = ?',
        whereArgs: [tipId],
      );
    }
  }
}
