import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../utils/stats.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/week_strip.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  final _repo = HabitRepository.instance;
  DateTime _day = today();
  List<Habit> _habits = [];
  Map<int, List<HabitLog>> _logs = {};
  bool _loading = true;

  int get _userId => context.read<AuthService>().user!.id!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habits = await _repo.habits(_userId);
    final logs = await _repo.logsByHabit(_userId);
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _logs = logs;
      _loading = false;
    });
  }

  LogStatus? _statusFor(Habit habit) {
    final key = dateKey(_day);
    for (final log in _logs[habit.id] ?? const <HabitLog>[]) {
      if (log.date == key) return log.status;
    }
    return null;
  }

  Future<void> _mark(Habit habit, LogStatus status) async {
    if (_statusFor(habit) == status) {
      await _repo.clearLog(habit.id!, _day);
    } else {
      await _repo.setLog(habit.id!, _day, status);
    }
    await _load();
  }

  Future<void> _openForm() async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const HabitFormScreen()));
    if (saved == true) _load();
  }

  Future<void> _openDetail(Habit habit) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habit.id!)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().user;
    final done = _habits.where((h) => _statusFor(h) == LogStatus.done).length;
    final firstName = user?.name.split(' ').first ?? '';
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Text(
                'Hello, $firstName 👋',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                friendlyDate(_day),
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              _SummaryCard(done: done, total: _habits.length, day: _day),
              const SizedBox(height: 16),
              WeekStrip(
                selected: _day,
                onSelected: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: 20),
              Text(
                isSameDay(_day, today())
                    ? 'Your habits for today'
                    : 'Habits on ${friendlyDate(_day)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_habits.isEmpty)
                const EmptyState(
                  icon: Icons.spa_outlined,
                  title: 'No habits yet',
                  message: 'Tap "New habit" to add the first thing you want to do every day.',
                )
              else
                for (final habit in _habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitCard(
                      habit: habit,
                      status: _statusFor(habit),
                      streak: HabitStats.fromLogs(_logs[habit.id] ?? [])
                          .currentStreak,
                      onMark: (s) => _mark(habit, s),
                      onTap: () => _openDetail(habit),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int done;
  final int total;
  final DateTime day;

  const _SummaryCard({
    required this.done,
    required this.total,
    required this.day,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;
    final String message;
    if (total == 0) {
      message = 'Create a habit to start tracking';
    } else if (done == total) {
      message = 'Perfect day! Everything is done 🎉';
    } else if (ratio >= 0.5) {
      message = 'Great progress, keep going!';
    } else {
      message = 'Every small step counts';
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          ProgressRing(
            value: ratio,
            size: 84,
            strokeWidth: 10,
            color: Colors.white,
            trackColor: Colors.white24,
            child: Text(
              '${(ratio * 100).round()}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$done of $total done',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
