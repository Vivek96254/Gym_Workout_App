import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/workout.dart';
import '../services/workout_service.dart';

/// Detailed view of a completed workout from history.
class WorkoutDetailScreen extends StatelessWidget {
  final Workout workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(workout.date);
    final timeStr = DateFormat('h:mm a').format(workout.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _deleteWorkout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date and time
            Text(dateStr,
                style: TextStyle(color: Colors.grey[300], fontSize: 16)),
            Text(timeStr,
                style: TextStyle(color: Colors.grey[500], fontSize: 14)),

            const SizedBox(height: 16),

            // Summary stats
            Row(
              children: [
                _SummaryTile(
                  icon: Icons.timer_outlined,
                  value: workout.formattedDuration,
                  label: 'Duration',
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                _SummaryTile(
                  icon: Icons.fitness_center,
                  value: '${workout.totalSets}',
                  label: 'Sets',
                  color: Colors.orange,
                ),
                const SizedBox(width: 12),
                _SummaryTile(
                  icon: Icons.monitor_weight_outlined,
                  value: '${workout.totalVolume.toStringAsFixed(0)} kg',
                  label: 'Volume',
                  color: Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            // Exercises
            ...workout.exercises.map((exercise) => Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exerciseName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Column headers
                      Row(
                        children: [
                          SizedBox(
                            width: 40,
                            child: Text('SET',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w600)),
                          ),
                          Expanded(
                            child: Text('WEIGHT',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w600)),
                          ),
                          Expanded(
                            child: Text('REPS',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ...exercise.sets.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final set = entry.value;
                        if (!set.completed) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${set.weight} kg',
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${set.reps}',
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                              SizedBox(
                                width: 40,
                                child: set.isPR
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.amber,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'PR',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 4),
                      Text(
                        'Volume: ${exercise.totalVolume.toStringAsFixed(0)} kg',
                        style: TextStyle(color: Colors.grey[500], fontSize: 13),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _deleteWorkout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Workout?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<WorkoutService>().deleteWorkout(workout.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Workout deleted'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 8),
              Text(
                value,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
