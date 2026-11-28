import 'dart:ui';

import '../theme.dart';
import '../utils/dates.dart';
import 'goal.dart';
import 'habit.dart';

enum GoalStatus {
  achieved('Achieved', AppColors.done),
  onTrack('On track', AppColors.primary),
  behind('Behind', Color(0xFFF76B15)),
  outOfReach('Out of reach', AppColors.missed);

  final String label;
  final Color color;

  const GoalStatus(this.label, this.color);
}

class GoalProgress {
  final Goal goal;
  final Habit habit;
  final DateRange range;
  final int done;

  const GoalProgress({
    required this.goal,
    required this.habit,
    required this.range,
    required this.done,
  });

  double get ratio => (done / goal.targetCount).clamp(0.0, 1.0);

  int get daysLeft {
    final left = range.end.difference(today()).inDays + 1;
    return left.clamp(0, range.days);
  }

  GoalStatus get status {
    if (done >= goal.targetCount) return GoalStatus.achieved;
    final remaining = goal.targetCount - done;
    if (remaining > daysLeft) return GoalStatus.outOfReach;
    final elapsed = range.days - daysLeft;
    final expected = goal.targetCount * elapsed / range.days;
    return done >= expected.floor() ? GoalStatus.onTrack : GoalStatus.behind;
  }
}
