import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

class HabitFormScreen extends StatefulWidget {
  final Habit? habit;

  const HabitFormScreen({super.key, this.habit});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late final _description = TextEditingController(
    text: widget.habit?.description,
  );
  late String _icon = widget.habit?.iconKey ?? habitIcons.keys.first;
  late int _color = widget.habit?.colorValue ?? habitColors.first;

  bool get _editing => widget.habit != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = context.read<AuthService>().user!.id!;
    final habit = _editing
        ? widget.habit!.copyWith(
            name: _name.text.trim(),
            description: _description.text.trim(),
            iconKey: _icon,
            colorValue: _color,
          )
        : Habit(
            userId: userId,
            name: _name.text.trim(),
            description: _description.text.trim(),
            iconKey: _icon,
            colorValue: _color,
            createdAt: DateTime.now(),
          );
    await HabitRepository.instance.saveHabit(habit);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_color);
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit habit' : 'New habit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(habitIcons[_icon], size: 48, color: color),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => validateRequired(v, 'a habit name'),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink coffee, Go to the gym',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Icon'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final entry in habitIcons.entries)
                  _Choice(
                    selected: entry.key == _icon,
                    color: color,
                    onTap: () => setState(() => _icon = entry.key),
                    child: Icon(
                      entry.value,
                      color: entry.key == _icon ? Colors.white : Colors.black54,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionTitle('Color'),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final value in habitColors)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _color = value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 36,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: Color(value),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: value == _color
                                ? Colors.black87
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: value == _color
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_editing ? 'Save changes' : 'Create habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}

class _Choice extends StatelessWidget {
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final Widget child;

  const _Choice({
    required this.selected,
    required this.color,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : Colors.black12),
        ),
        child: child,
      ),
    );
  }
}
