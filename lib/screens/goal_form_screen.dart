import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/habit_repository.dart';
import '../models/goal.dart';
import '../models/habit.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

class GoalFormScreen extends StatefulWidget {
  final Goal? goal;

  const GoalFormScreen({super.key, this.goal});

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.goal?.title);
  late GoalPeriod _period = widget.goal?.period ?? GoalPeriod.month;
  late int _target = widget.goal?.targetCount ?? 12;
  int? _habitId;
  List<Habit> _habits = [];

  bool get _editing => widget.goal != null;
  int get _maxTarget => _period == GoalPeriod.week ? 7 : 31;

  @override
  void initState() {
    super.initState();
    _habitId = widget.goal?.habitId;
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final userId = context.read<AuthService>().user!.id!;
    final habits = await HabitRepository.instance.habits(userId);
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _habitId ??= habits.isEmpty ? null : habits.first.id;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _habitId == null) return;
    final goal = Goal(
      id: widget.goal?.id,
      userId: context.read<AuthService>().user!.id!,
      habitId: _habitId!,
      title: _title.text.trim(),
      targetCount: _target,
      period: _period,
      createdAt: widget.goal?.createdAt ?? DateTime.now(),
    );
    await HabitRepository.instance.saveGoal(goal);
    if (mounted) Navigator.of(context).pop(true);
  }

  void _suggestTitle() {
    if (_title.text.isNotEmpty || _habitId == null) return;
    final habit = _habits.firstWhere((h) => h.id == _habitId);
    _title.text = '${habit.name} $_target times a ${_period.name}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit goal' : 'New goal')),
      body: _habits.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _habitId,
                    decoration: const InputDecoration(labelText: 'Habit'),
                    items: [
                      for (final h in _habits)
                        DropdownMenuItem(
                          value: h.id,
                          child: Row(
                            children: [
                              Icon(h.icon, color: h.color, size: 20),
                              const SizedBox(width: 10),
                              Text(h.name),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _habitId = v),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Period',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<GoalPeriod>(
                    segments: const [
                      ButtonSegment(
                        value: GoalPeriod.week,
                        label: Text('Weekly'),
                        icon: Icon(Icons.view_week_outlined),
                      ),
                      ButtonSegment(
                        value: GoalPeriod.month,
                        label: Text('Monthly'),
                        icon: Icon(Icons.calendar_month_outlined),
                      ),
                    ],
                    selected: {_period},
                    onSelectionChanged: (s) => setState(() {
                      _period = s.first;
                      if (_target > _maxTarget) _target = _maxTarget;
                    }),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Target: $_target times per ${_period.name}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: _target > 1
                            ? () => setState(() => _target--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Slider(
                          value: _target.toDouble(),
                          min: 1,
                          max: _maxTarget.toDouble(),
                          divisions: _maxTarget - 1,
                          label: '$_target',
                          onChanged: (v) => setState(() => _target = v.round()),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _target < _maxTarget
                            ? () => setState(() => _target++)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => validateRequired(v, 'a goal title'),
                    decoration: InputDecoration(
                      labelText: 'Goal title',
                      hintText: 'e.g. Visit 12 workouts a month',
                      suffixIcon: IconButton(
                        tooltip: 'Suggest title',
                        icon: const Icon(Icons.auto_awesome),
                        onPressed: () => setState(_suggestTitle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.flag),
                    label: Text(_editing ? 'Save changes' : 'Create goal'),
                  ),
                ],
              ),
            ),
    );
  }
}
