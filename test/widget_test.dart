import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/habit_log.dart';
import 'package:habit_tracker/utils/dates.dart';
import 'package:habit_tracker/utils/stats.dart';
import 'package:habit_tracker/utils/validators.dart';

HabitLog _log(DateTime day, LogStatus status) =>
    HabitLog(habitId: 1, date: dateKey(day), status: status, createdAt: DateTime.now());

void main() {
  test('streaks are calculated from consecutive done days', () {
    final t = today();
    final logs = [
      _log(t, LogStatus.done),
      _log(t.subtract(const Duration(days: 1)), LogStatus.done),
      _log(t.subtract(const Duration(days: 2)), LogStatus.missed),
      for (var i = 3; i < 7; i++) _log(t.subtract(Duration(days: i)), LogStatus.done),
    ];
    final stats = HabitStats.fromLogs(logs);
    expect(stats.currentStreak, 2);
    expect(stats.bestStreak, 4);
    expect(stats.totalDone, 6);
    expect(stats.totalMissed, 1);
  });

  test('week and month ranges', () {
    final week = weekRange(DateTime(2026, 11, 25));
    expect(week.start, DateTime(2026, 11, 23));
    expect(week.days, 7);
    final month = monthRange(DateTime(2026, 2, 10));
    expect(month.end, DateTime(2026, 2, 28));
  });

  test('validators', () {
    expect(validateEmail('user@example.com'), isNull);
    expect(validateEmail('wrong'), isNotNull);
    expect(validatePassword('abc'), isNotNull);
    expect(validatePassword('secret1'), isNull);
  });
}
