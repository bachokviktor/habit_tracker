import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/habit_repository.dart';
import '../models/goal.dart';
import '../models/goal_progress.dart';
import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/goal_card.dart';
import '../widgets/period_chart.dart';
import '../widgets/progress_ring.dart';
import 'goal_form_screen.dart';

class GoalDetailScreen extends StatefulWidget {
  final Goal goal;
  final Habit habit;

  const GoalDetailScreen({super.key, required this.goal, required this.habit});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  static const _historyLength = 6;

  final _repo = HabitRepository.instance;
  late Goal _goal = widget.goal;
  late Habit _habit = widget.habit;
  GoalProgress? _current;
  List<PeriodValue> _history = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habit = await _repo.habit(_goal.habitId);
    if (habit == null) return;
    var range = _goal.rangeFor(today());
    final current = GoalProgress(
      goal: _goal,
      habit: habit,
      range: range,
      done: await _repo.doneCount(_goal.habitId, range),
    );
    final history = <PeriodValue>[];
    for (var i = 0; i < _historyLength; i++) {
      history.insert(
        0,
        PeriodValue(
          _rangeLabel(range),
          await _repo.doneCount(_goal.habitId, range),
        ),
      );
      range = _goal.previousRange(range);
    }
    if (!mounted) return;
    setState(() {
      _habit = habit;
      _current = current;
      _history = history;
    });
  }

  String _rangeLabel(DateRange range) => _goal.period == GoalPeriod.month
      ? DateFormat('MMM').format(range.start)
      : DateFormat('d.MM').format(range.start);

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => GoalFormScreen(goal: _goal)),
    );
    if (saved != true) return;
    final goals = await _repo.goals(_goal.userId);
    _goal = goals.firstWhere((g) => g.id == _goal.id);
    _load();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text(
          'The goal "${_goal.title}" will be removed. Habit history stays intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.missed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _repo.deleteGoal(_goal.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal'),
        actions: [
          IconButton(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
          ),
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: current == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          _goal.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormat('d MMM').format(current.range.start)} – '
                          '${DateFormat('d MMM yyyy').format(current.range.end)}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 20),
                        ProgressRing(
                          value: current.ratio,
                          size: 170,
                          strokeWidth: 16,
                          color: _habit.color,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_habit.icon, color: _habit.color),
                              Text(
                                '${current.done}/${_goal.targetCount}',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${(current.ratio * 100).round()}%',
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        StatusChip(status: current.status),
                        const SizedBox(height: 12),
                        Text(
                          _hint(current),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last $_historyLength ${_goal.periodLabel}s',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PeriodChart(
                          values: _history,
                          target: _goal.targetCount,
                          color: _habit.color,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  String _hint(GoalProgress p) {
    final remaining = _goal.targetCount - p.done;
    return switch (p.status) {
      GoalStatus.achieved =>
        'Goal reached for this ${_goal.periodLabel}. Great job!',
      GoalStatus.outOfReach =>
        'Only ${p.daysLeft} days left, but $remaining more needed. Try again next ${_goal.periodLabel}.',
      _ => '$remaining more to go in ${p.daysLeft} days.',
    };
  }
}
