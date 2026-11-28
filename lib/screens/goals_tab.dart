import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/habit_repository.dart';
import '../models/goal_progress.dart';
import '../services/auth_service.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/goal_card.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';

class GoalsTab extends StatefulWidget {
  const GoalsTab({super.key});

  @override
  State<GoalsTab> createState() => _GoalsTabState();
}

class _GoalsTabState extends State<GoalsTab> {
  final _repo = HabitRepository.instance;
  List<GoalProgress> _items = [];
  bool _hasHabits = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = context.read<AuthService>().user!.id!;
    final habits = {for (final h in await _repo.habits(userId)) h.id!: h};
    final goals = await _repo.goals(userId);
    final items = <GoalProgress>[];
    for (final goal in goals) {
      final range = goal.rangeFor(today());
      items.add(
        GoalProgress(
          goal: goal,
          habit: habits[goal.habitId]!,
          range: range,
          done: await _repo.doneCount(goal.habitId, range),
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _hasHabits = habits.isNotEmpty;
      _loading = false;
    });
  }

  Future<void> _add() async {
    if (!_hasHabits) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a habit first, then set a goal for it'),
        ),
      );
      return;
    }
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const GoalFormScreen()));
    if (saved == true) _load();
  }

  Future<void> _open(GoalProgress item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GoalDetailScreen(goal: item.goal, habit: item.habit),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final achieved = _items
        .where((i) => i.status == GoalStatus.achieved)
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.flag),
        label: const Text('New goal'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                children: [
                  if (_items.isEmpty)
                    const EmptyState(
                      icon: Icons.flag_outlined,
                      title: 'No goals yet',
                      message: 'Set a target like "Visit 12 workouts a month" and track your progress here.',
                    )
                  else ...[
                    Text(
                      '$achieved of ${_items.length} goals achieved this period',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final item in _items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GoalCard(
                          progress: item,
                          onTap: () => _open(item),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}
