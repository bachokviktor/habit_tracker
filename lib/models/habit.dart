import 'package:flutter/material.dart';

class Habit {
  final int? id;
  final int userId;
  final String name;
  final String description;
  final String iconKey;
  final int colorValue;
  final DateTime createdAt;

  const Habit({
    this.id,
    required this.userId,
    required this.name,
    this.description = '',
    required this.iconKey,
    required this.colorValue,
    required this.createdAt,
  });

  Color get color => Color(colorValue);
  IconData get icon => habitIcons[iconKey] ?? Icons.check_circle;

  Habit copyWith({
    String? name,
    String? description,
    String? iconKey,
    int? colorValue,
  }) => Habit(
    id: id,
    userId: userId,
    name: name ?? this.name,
    description: description ?? this.description,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'description': description,
    'icon': iconKey,
    'color': colorValue,
    'created_at': createdAt.toIso8601String(),
  };

  factory Habit.fromMap(Map<String, Object?> map) => Habit(
    id: map['id'] as int,
    userId: map['user_id'] as int,
    name: map['name'] as String,
    description: (map['description'] as String?) ?? '',
    iconKey: map['icon'] as String,
    colorValue: map['color'] as int,
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}

const Map<String, IconData> habitIcons = {
  'workout': Icons.fitness_center,
  'run': Icons.directions_run,
  'walk': Icons.directions_walk,
  'water': Icons.water_drop,
  'coffee': Icons.local_cafe,
  'book': Icons.menu_book,
  'study': Icons.school,
  'meditate': Icons.self_improvement,
  'sleep': Icons.bedtime,
  'food': Icons.restaurant,
  'code': Icons.code,
  'music': Icons.music_note,
  'pill': Icons.medication,
  'clean': Icons.cleaning_services,
  'no_smoking': Icons.smoke_free,
  'heart': Icons.favorite,
};

const List<int> habitColors = [
  0xFF5B5BD6,
  0xFF0E9F8E,
  0xFFE5484D,
  0xFFF76B15,
  0xFFE2A300,
  0xFF30A46C,
  0xFF0090FF,
  0xFFD6409F,
];
