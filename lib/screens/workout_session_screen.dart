import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../providers/workout_provider.dart';
import '../widgets/set_row.dart';
import '../widgets/timer_widget.dart';
import 'exercise_library_screen.dart';

/// The active workout logging screen. Core of the app experience.
/// Supports adding exercises, logging sets, rest timer, and finishing.
class WorkoutSessionScreen extends StatelessWidget {
  const WorkoutSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final workout = provider.activeWorkout;
    final theme = Theme.of(context);

    if (workout == null) {
      return const Scaffold(
        body: Center(child: Text('No active workout')),
      );
    }

    final elapsed = provider.elapsedSeconds;
    final minutes = elapsed ~/ 60;
    final seconds = elapsed % 60;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          // Allow going back but keep workout running
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: GestureDetector(
            onTap: () => _editWorkoutName(context, provider),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    workout.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.edit, size: 16),
              ],
            ),
          ),
          actions: [
            // Timer display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            // Finish button
            TextButton(
              onPressed: () => _finishWorkout(context, provider),
              child: const Text(
                'Finish',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Rest timer (shown when active)
            if (provider.restRemaining > 0)
              TimerWidget(
                secondsRemaining: provider.restRemaining,
                isRunning: provider.restRunning,
                onPause: provider.pauseRestTimer,
                onResume: provider.resumeRestTimer,
                onReset: provider.resetRestTimer,
                onDismiss: provider.dismissRestTimer,
                onAdjust: (delta) {
                  final newTime = (provider.restRemaining + delta).clamp(0, 600);
                  provider.startRestTimer(seconds: newTime);
                },
              ),

            // Exercise list
            Expanded(
              child: workout.exercises.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_circle_outline,
                              size: 64, color: Colors.grey[600]),
                          const SizedBox(height: 16),
                          Text(
                            'Add an exercise to begin',
                            style: TextStyle(
                                color: Colors.grey[400], fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: workout.exercises.length,
                      itemBuilder: (context, exerciseIndex) {
                        final exercise = workout.exercises[exerciseIndex];
                        return _ExerciseCard(
                          exerciseIndex: exerciseIndex,
                          exerciseName: exercise.exerciseName,
                          sets: exercise.sets,
                          provider: provider,
                        );
                      },
                    ),
            ),
          ],
        ),
        // Floating add exercise button
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _addExercise(context, provider),
          icon: const Icon(Icons.add),
          label: const Text('Add Exercise'),
        ),
      ),
    );
  }

  Future<void> _addExercise(
      BuildContext context, WorkoutProvider provider) async {
    final exercise = await Navigator.push<Exercise>(
      context,
      MaterialPageRoute(
        builder: (_) => const ExerciseLibraryScreen(pickMode: true),
      ),
    );
    if (exercise != null) {
      provider.addExercise(exercise.id, exercise.name);
    }
  }

  void _editWorkoutName(BuildContext context, WorkoutProvider provider) {
    final controller =
        TextEditingController(text: provider.activeWorkout?.name ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. Push Day, Leg Day',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                provider.updateWorkoutName(controller.text);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _finishWorkout(
      BuildContext context, WorkoutProvider provider) async {
    final hasCompletedSets = provider.activeWorkout?.exercises
            .any((e) => e.sets.any((s) => s.completed)) ??
        false;

    if (!hasCompletedSets) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard Workout?'),
          content: const Text(
              'No sets have been completed. Do you want to discard this workout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep Going'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard == true) {
        provider.cancelWorkout();
        if (context.mounted) Navigator.pop(context);
      }
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish Workout?'),
        content: Text(
          '${provider.activeWorkout!.exercises.length} exercises completed.\nSave this workout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await provider.finishWorkout();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout saved!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _ExerciseCard extends StatelessWidget {
  final int exerciseIndex;
  final String exerciseName;
  final List sets;
  final WorkoutProvider provider;

  const _ExerciseCard({
    required this.exerciseIndex,
    required this.exerciseName,
    required this.sets,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    exerciseName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.grey[400]),
                  onSelected: (value) {
                    if (value == 'remove') {
                      provider.removeExercise(exerciseIndex);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Remove Exercise',
                              style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Column headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const SizedBox(width: 36),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('WEIGHT',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('REPS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 56),
              ],
            ),
          ),

          // Sets
          ...sets.asMap().entries.map((entry) {
            final setIndex = entry.key;
            final set = entry.value;
            return SetRow(
              setNumber: setIndex + 1,
              workoutSet: set,
              onWeightChanged: (w) =>
                  provider.updateSet(exerciseIndex, setIndex, weight: w),
              onRepsChanged: (r) =>
                  provider.updateSet(exerciseIndex, setIndex, reps: r),
              onToggleCompleted: () =>
                  provider.toggleSetCompleted(exerciseIndex, setIndex),
              onDelete: sets.length > 1
                  ? () => provider.removeSet(exerciseIndex, setIndex)
                  : null,
            );
          }),

          // Add set button
          Padding(
            padding: const EdgeInsets.all(8),
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => provider.addSet(exerciseIndex),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Set'),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
