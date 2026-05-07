import 'package:flutter/material.dart';
import '../models/exercise.dart';

/// Reusable tile for displaying an exercise in lists.
/// Shows name, muscle groups, equipment, and optional trailing widget.
class ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ExerciseTile({
    super.key,
    required this.exercise,
    this.onTap,
    this.trailing,
  });

  static const Map<String, IconData> muscleIcons = {
    'Chest': Icons.fitness_center,
    'Back': Icons.airline_seat_flat,
    'Legs': Icons.directions_walk,
    'Shoulders': Icons.accessibility_new,
    'Arms': Icons.front_hand,
    'Core': Icons.self_improvement,
  };

  static const Map<String, Color> muscleColors = {
    'Chest': Color(0xFFE53935),
    'Back': Color(0xFF1E88E5),
    'Legs': Color(0xFF43A047),
    'Shoulders': Color(0xFFFB8C00),
    'Arms': Color(0xFF8E24AA),
    'Core': Color(0xFF00ACC1),
  };

  @override
  Widget build(BuildContext context) {
    final color = muscleColors[exercise.primaryMuscle] ?? Colors.grey;
    final icon = muscleIcons[exercise.primaryMuscle] ?? Icons.fitness_center;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(40),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          exercise.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          '${exercise.primaryMuscle} • ${exercise.equipment}',
          style: TextStyle(color: Colors.grey[400], fontSize: 13),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
