import 'package:sqflite/sqflite.dart';

import '../models/goal.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../utils/dates.dart';
import 'app_database.dart';

class HabitRepository {
  HabitRepository._();

  static final HabitRepository instance = HabitRepository._();

  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<Habit>> habits(int userId) async {
    final rows = await (await _db).query(
      'habits',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at',
    );
    return rows.map(Habit.fromMap).toList();
  }

  Future<Habit?> habit(int id) async {
    final rows = await (await _db).query(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : Habit.fromMap(rows.first);
  }

  Future<int> saveHabit(Habit habit) async {
    final db = await _db;
    if (habit.id == null) {
      return db.insert('habits', habit.toMap()..remove('id'));
    }
    await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
    return habit.id!;
  }

  Future<void> deleteHabit(int id) async {
    await (await _db).delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<int, HabitLog>> logsForDay(int userId, DateTime day) async {
    final rows = await (await _db).rawQuery(
      '''
      SELECT l.* FROM habit_logs l
      JOIN habits h ON h.id = l.habit_id
      WHERE h.user_id = ? AND l.date = ?
    ''',
      [userId, dateKey(day)],
    );
    return {for (final log in rows.map(HabitLog.fromMap)) log.habitId: log};
  }

  Future<List<HabitLog>> logsForHabit(int habitId) async {
    final rows = await (await _db).query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'date DESC',
    );
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<Map<int, List<HabitLog>>> logsByHabit(int userId) async {
    final rows = await (await _db).rawQuery(
      '''
      SELECT l.* FROM habit_logs l
      JOIN habits h ON h.id = l.habit_id
      WHERE h.user_id = ?
      ORDER BY l.date DESC
    ''',
      [userId],
    );
    final result = <int, List<HabitLog>>{};
    for (final log in rows.map(HabitLog.fromMap)) {
      result.putIfAbsent(log.habitId, () => []).add(log);
    }
    return result;
  }

  Future<void> setLog(
    int habitId,
    DateTime day,
    LogStatus status, {
    String note = '',
  }) async {
    final log = HabitLog(
      habitId: habitId,
      date: dateKey(day),
      status: status,
      note: note,
      createdAt: DateTime.now(),
    );
    await (await _db).insert(
      'habit_logs',
      log.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearLog(int habitId, DateTime day) async {
    await (await _db).delete(
      'habit_logs',
      where: 'habit_id = ? AND date = ?',
      whereArgs: [habitId, dateKey(day)],
    );
  }

  Future<int> doneCount(int habitId, DateRange range) async {
    final result = await (await _db).rawQuery(
      '''
      SELECT COUNT(*) AS c FROM habit_logs
      WHERE habit_id = ? AND status = 1 AND date BETWEEN ? AND ?
    ''',
      [habitId, dateKey(range.start), dateKey(range.end)],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> totalDone(int userId) async {
    final result = await (await _db).rawQuery(
      '''
      SELECT COUNT(*) FROM habit_logs l
      JOIN habits h ON h.id = l.habit_id
      WHERE h.user_id = ? AND l.status = 1
    ''',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Goal>> goals(int userId) async {
    final rows = await (await _db).query(
      'goals',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at',
    );
    return rows.map(Goal.fromMap).toList();
  }

  Future<int> saveGoal(Goal goal) async {
    final db = await _db;
    if (goal.id == null) {
      return db.insert('goals', goal.toMap()..remove('id'));
    }
    await db.update(
      'goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
    return goal.id!;
  }

  Future<void> deleteGoal(int id) async {
    await (await _db).delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
