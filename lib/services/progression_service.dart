import 'workout_service.dart';

/// Automatic weight progression suggestions.
///
/// Rule: If user completed all sets with reps >= target reps in the last workout,
/// suggest increasing weight by a configurable increment (default +2.5 kg).
class ProgressionService {
  final WorkoutService _workoutService;

  static const double defaultIncrement = 2.5;
  static const int defaultTargetReps = 8;

  ProgressionService(this._workoutService);

  /// Returns a suggested weight for the next workout for a given exercise.
  /// If the user hit all target reps in their last session, suggests an increase.
  /// Otherwise returns the last used weight.
  double? getSuggestedWeight(String exerciseId, {int targetReps = defaultTargetReps}) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    if (workouts.isEmpty) return null;

    final lastWorkout = workouts.first;
    final exerciseData = lastWorkout.exercises
        .where((e) => e.exerciseId == exerciseId)
        .toList();
    if (exerciseData.isEmpty) return null;

    final lastExercise = exerciseData.first;
    final completedSets = lastExercise.sets.where((s) => s.completed).toList();
    if (completedSets.isEmpty) return null;

    final lastWeight = completedSets.first.weight;

    // Check if all completed sets met or exceeded the target reps
    final allSetsMetTarget = completedSets.every((s) => s.reps >= targetReps);

    if (allSetsMetTarget && completedSets.length >= 2) {
      return lastWeight + defaultIncrement;
    }

    return lastWeight;
  }

  /// Returns the last used weight for a given exercise (for pre-filling inputs).
  double? getLastWeight(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    if (workouts.isEmpty) return null;

    final lastWorkout = workouts.first;
    for (final exercise in lastWorkout.exercises) {
      if (exercise.exerciseId == exerciseId) {
        final completedSets = exercise.sets.where((s) => s.completed).toList();
        if (completedSets.isNotEmpty) {
          return completedSets.last.weight;
        }
      }
    }
    return null;
  }

  /// Returns the last used reps for a given exercise.
  int? getLastReps(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    if (workouts.isEmpty) return null;

    final lastWorkout = workouts.first;
    for (final exercise in lastWorkout.exercises) {
      if (exercise.exerciseId == exerciseId) {
        final completedSets = exercise.sets.where((s) => s.completed).toList();
        if (completedSets.isNotEmpty) {
          return completedSets.last.reps;
        }
      }
    }
    return null;
  }
}
