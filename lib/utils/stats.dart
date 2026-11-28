import '../models/habit_log.dart';
import 'dates.dart';

class HabitStats {
  final int currentStreak;
  final int bestStreak;
  final int totalDone;
  final int totalMissed;
  final double completionRate;

  const HabitStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalDone,
    required this.totalMissed,
    required this.completionRate,
  });

  factory HabitStats.fromLogs(List<HabitLog> logs) {
    final doneDays = logs
        .where((l) => l.isDone)
        .map((l) => parseDateKey(l.date))
        .toSet();
    final missed = logs.length - doneDays.length;

    var cursor = today();
    if (!doneDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var current = 0;
    while (doneDays.contains(cursor)) {
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final sorted = doneDays.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in sorted) {
      run = previous != null && day.difference(previous).inDays == 1
          ? run + 1
          : 1;
      if (run > best) best = run;
      previous = day;
    }

    return HabitStats(
      currentStreak: current,
      bestStreak: best,
      totalDone: doneDays.length,
      totalMissed: missed,
      completionRate: logs.isEmpty ? 0 : doneDays.length / logs.length,
    );
  }
}
