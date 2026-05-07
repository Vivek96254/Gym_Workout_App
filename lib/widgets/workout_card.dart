import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart';

/// Displays a workout summary card for use in history lists.
class WorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback? onTap;

  const WorkoutCard({
    super.key,
    required this.workout,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMM d, yyyy').format(workout.date);
    final timeStr = DateFormat('h:mm a').format(workout.date);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      workout.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                timeStr,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
              const SizedBox(height: 12),
              // Exercise names
              ...workout.exercises.take(4).map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '${e.completedSets}× ${e.exerciseName}',
                      style: TextStyle(color: Colors.grey[300], fontSize: 14),
                    ),
                  )),
              if (workout.exercises.length > 4)
                Text(
                  '+${workout.exercises.length - 4} more',
                  style: TextStyle(color: Colors.grey[500], fontSize: 13),
                ),
              const SizedBox(height: 12),
              // Stats row
              Row(
                children: [
                  _StatChip(
                    icon: Icons.timer_outlined,
                    label: workout.formattedDuration,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  _StatChip(
                    icon: Icons.fitness_center,
                    label: '${workout.totalSets} sets',
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  _StatChip(
                    icon: Icons.monitor_weight_outlined,
                    label: '${workout.totalVolume.toStringAsFixed(0)} kg',
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }
}
