import 'package:intl/intl.dart';

final _keyFormat = DateFormat('yyyy-MM-dd');

String dateKey(DateTime d) => _keyFormat.format(d);

DateTime parseDateKey(String key) => _keyFormat.parse(key);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime today() => dateOnly(DateTime.now());

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange(this.start, this.end);

  int get days => end.difference(start).inDays + 1;

  bool contains(DateTime d) => !d.isBefore(start) && !d.isAfter(end);
}

DateRange weekRange(DateTime day) {
  final start = dateOnly(day).subtract(Duration(days: day.weekday - 1));
  return DateRange(start, start.add(const Duration(days: 6)));
}

DateRange monthRange(DateTime day) => DateRange(
  DateTime(day.year, day.month, 1),
  DateTime(day.year, day.month + 1, 0),
);

String friendlyDate(DateTime d) {
  final t = today();
  if (isSameDay(d, t)) return 'Today';
  if (isSameDay(d, t.subtract(const Duration(days: 1)))) return 'Yesterday';
  return DateFormat('EEE, d MMM yyyy').format(d);
}
