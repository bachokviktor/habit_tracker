enum LogStatus { missed, done }

class HabitLog {
  final int? id;
  final int habitId;
  final String date;
  final LogStatus status;
  final String note;
  final DateTime createdAt;

  const HabitLog({
    this.id,
    required this.habitId,
    required this.date,
    required this.status,
    this.note = '',
    required this.createdAt,
  });

  bool get isDone => status == LogStatus.done;

  Map<String, Object?> toMap() => {
    'id': id,
    'habit_id': habitId,
    'date': date,
    'status': status.index,
    'note': note,
    'created_at': createdAt.toIso8601String(),
  };

  factory HabitLog.fromMap(Map<String, Object?> map) => HabitLog(
    id: map['id'] as int,
    habitId: map['habit_id'] as int,
    date: map['date'] as String,
    status: LogStatus.values[map['status'] as int],
    note: (map['note'] as String?) ?? '',
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
