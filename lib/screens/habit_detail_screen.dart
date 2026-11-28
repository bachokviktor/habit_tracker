import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../utils/stats.dart';
import '../widgets/heatmap_calendar.dart';
import '../widgets/stat_tile.dart';
import 'habit_form_screen.dart';

class HabitDetailScreen extends StatefulWidget {
  final int habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  final _repo = HabitRepository.instance;
  Habit? _habit;
  List<HabitLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final habit = await _repo.habit(widget.habitId);
    final logs = await _repo.logsForHabit(widget.habitId);
    if (!mounted) return;
    setState(() {
      _habit = habit;
      _logs = logs;
    });
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => HabitFormScreen(habit: _habit)),
    );
    if (saved == true) _load();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Delete habit?'),
        content: Text(
          '"${_habit!.name}", its whole history and all related goals will be removed permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.missed,
              minimumSize: const Size(0, 40),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _repo.deleteHabit(widget.habitId);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _logPastDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: today(),
      firstDate: today().subtract(const Duration(days: 365)),
      lastDate: today(),
    );
    if (picked == null || !mounted) return;
    final status = await showModalBottomSheet<LogStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) => _StatusSheet(date: picked),
    );
    if (status == null) return;
    await _repo.setLog(widget.habitId, picked, status);
    _load();
  }

  Future<void> _toggle(HabitLog log) async {
    final next = log.isDone ? LogStatus.missed : LogStatus.done;
    await _repo.setLog(
      widget.habitId,
      parseDateKey(log.date),
      next,
      note: log.note,
    );
    _load();
  }

  Future<void> _remove(HabitLog log) async {
    await _repo.clearLog(widget.habitId, parseDateKey(log.date));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final habit = _habit;
    if (habit == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final stats = HabitStats.fromLogs(_logs);
    return Scaffold(
      appBar: AppBar(
        title: Text(habit.name),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _logPastDay,
        icon: const Icon(Icons.edit_calendar),
        label: const Text('Log a day'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _Header(habit: habit),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.9,
            children: [
              StatTile(
                icon: Icons.local_fire_department,
                color: AppColors.accent,
                value: '${stats.currentStreak}',
                label: 'Current streak',
              ),
              StatTile(
                icon: Icons.emoji_events_outlined,
                color: const Color(0xFFE2A300),
                value: '${stats.bestStreak}',
                label: 'Best streak',
              ),
              StatTile(
                icon: Icons.check_circle_outline,
                color: AppColors.done,
                value: '${stats.totalDone}',
                label: 'Times done',
              ),
              StatTile(
                icon: Icons.percent,
                color: AppColors.primary,
                value: '${(stats.completionRate * 100).round()}%',
                label: 'Success rate',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Activity',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  HeatmapCalendar(
                    statuses: {for (final l in _logs) l.date: l.status},
                    color: habit.color,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'History (${_logs.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (_logs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No records yet',
                  style: TextStyle(color: Colors.black45),
                ),
              ),
            ),
          for (final log in _logs)
            _HistoryTile(
              log: log,
              onToggle: () => _toggle(log),
              onRemove: () => _remove(log),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Habit habit;

  const _Header({required this.habit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: habit.color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(habit.icon, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (habit.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    habit.description,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Since ${DateFormat('d MMM yyyy').format(habit.createdAt)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HabitLog log;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  const _HistoryTile({
    required this.log,
    required this.onToggle,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final color = log.isDone ? AppColors.done : AppColors.missed;
    return Dismissible(
      key: ValueKey('${log.habitId}-${log.date}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.missed,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(log.isDone ? Icons.check : Icons.close, color: color),
        ),
        title: Text(friendlyDate(parseDateKey(log.date))),
        subtitle: Text(
          '${log.isDone ? 'Done' : 'Missed'} · logged at ${DateFormat('HH:mm, d MMM').format(log.createdAt)}',
        ),
        trailing: IconButton(
          tooltip: 'Switch status',
          icon: const Icon(Icons.swap_horiz),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

class _StatusSheet extends StatelessWidget {
  final DateTime date;

  const _StatusSheet({required this.date});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              friendlyDate(date),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.missed,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => Navigator.pop(context, LogStatus.missed),
                    icon: const Icon(Icons.close),
                    label: const Text('Missed'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.done,
                    ),
                    onPressed: () => Navigator.pop(context, LogStatus.done),
                    icon: const Icon(Icons.check),
                    label: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
