import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/habit_log.dart';
import '../theme.dart';
import '../utils/dates.dart';

class HeatmapCalendar extends StatelessWidget {
  final Map<String, LogStatus> statuses;
  final Color color;
  final int weeks;

  const HeatmapCalendar({
    super.key,
    required this.statuses,
    required this.color,
    this.weeks = 15,
  });

  @override
  Widget build(BuildContext context) {
    final now = today();
    final firstMonday = weekRange(now).start
        .subtract(Duration(days: 7 * (weeks - 1)));
    return LayoutBuilder(
      builder: (context, constraints) {
        const labelWidth = 22.0;
        const gap = 4.0;
        final cell = (constraints.maxWidth - labelWidth - gap * weeks) / weeks;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: labelWidth),
              child: Row(
                children: [
                  for (var w = 0; w < weeks; w++)
                    SizedBox(
                      width: cell + gap,
                      child: Text(
                        _monthLabel(firstMonday.add(Duration(days: 7 * w)), w),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black45,
                        ),
                        overflow: TextOverflow.visible,
                        softWrap: false,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var d = 0; d < 7; d++)
              Padding(
                padding: const EdgeInsets.only(bottom: gap),
                child: Row(
                  children: [
                    SizedBox(
                      width: labelWidth,
                      child: Text(
                        d.isEven ? 'MTWTFSS'[d] : '',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black45,
                        ),
                      ),
                    ),
                    for (var w = 0; w < weeks; w++)
                      Padding(
                        padding: const EdgeInsets.only(right: gap),
                        child: _cell(
                          firstMonday.add(Duration(days: 7 * w + d)),
                          now,
                          cell,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                _legend(color, 'Done'),
                const SizedBox(width: 16),
                _legend(AppColors.missed.withValues(alpha: 0.7), 'Missed'),
                const SizedBox(width: 16),
                _legend(Colors.black.withValues(alpha: 0.06), 'No record'),
              ],
            ),
          ],
        );
      },
    );
  }

  String _monthLabel(DateTime weekStart, int index) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    if (index == 0) return DateFormat('MMM').format(weekStart);
    return weekEnd.day <= 7 ? DateFormat('MMM').format(weekEnd) : '';
  }

  Widget _cell(DateTime day, DateTime now, double size) {
    final status = statuses[dateKey(day)];
    final future = day.isAfter(now);
    final Color fill = switch (status) {
      LogStatus.done => color,
      LogStatus.missed => AppColors.missed.withValues(alpha: 0.7),
      null =>
        future ? Colors.transparent : Colors.black.withValues(alpha: 0.06),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.25),
        border: isSameDay(day, now)
            ? Border.all(color: Colors.black54, width: 1.5)
            : null,
      ),
    );
  }

  Widget _legend(Color c, String label) => Row(
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ],
  );
}
