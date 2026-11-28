import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_log.dart';
import '../theme.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final LogStatus? status;
  final int streak;
  final ValueChanged<LogStatus> onMark;
  final VoidCallback onTap;

  const HabitCard({
    super.key,
    required this.habit,
    required this.status,
    required this.streak,
    required this.onMark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = status == LogStatus.done;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: habit.color, width: 5)),
            color: done ? habit.color.withValues(alpha: 0.08) : Colors.white,
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: habit.color.withValues(alpha: 0.15),
                child: Icon(habit.icon, color: habit.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.black38,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: 16,
                          color: streak > 0 ? AppColors.accent : Colors.black26,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          streak == 1 ? '1 day streak' : '$streak day streak',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _StatusButton(
                icon: Icons.close_rounded,
                active: status == LogStatus.missed,
                color: AppColors.missed,
                tooltip: 'Mark as missed',
                onTap: () => onMark(LogStatus.missed),
              ),
              const SizedBox(width: 8),
              _StatusButton(
                icon: Icons.check_rounded,
                active: done,
                color: AppColors.done,
                tooltip: 'Mark as done',
                onTap: () => onMark(LogStatus.done),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _StatusButton({
    required this.icon,
    required this.active,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : Colors.transparent,
            border: Border.all(
              color: active ? color : Colors.black12,
              width: 2,
            ),
          ),
          child: Icon(icon, color: active ? Colors.white : Colors.black38),
        ),
      ),
    );
  }
}
