import '../utils/dates.dart';

enum GoalPeriod { week, month }

class Goal {
  final int? id;
  final int userId;
  final int habitId;
  final String title;
  final int targetCount;
  final GoalPeriod period;
  final DateTime createdAt;

  const Goal({
    this.id,
    required this.userId,
    required this.habitId,
    required this.title,
    required this.targetCount,
    required this.period,
    required this.createdAt,
  });

  String get periodLabel => period == GoalPeriod.week ? 'week' : 'month';

  DateRange rangeFor(DateTime day) =>
      period == GoalPeriod.week ? weekRange(day) : monthRange(day);

  DateRange previousRange(DateRange range) =>
      rangeFor(range.start.subtract(const Duration(days: 1)));

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'habit_id': habitId,
    'title': title,
    'target_count': targetCount,
    'period': period.name,
    'created_at': createdAt.toIso8601String(),
  };

  factory Goal.fromMap(Map<String, Object?> map) => Goal(
    id: map['id'] as int,
    userId: map['user_id'] as int,
    habitId: map['habit_id'] as int,
    title: map['title'] as String,
    targetCount: map['target_count'] as int,
    period: GoalPeriod.values.byName(map['period'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
