import '../models/workout_set.dart';
import 'workout_service.dart';

/// Detects personal records by comparing current set performance
/// against all historical data for the same exercise.
class PRService {
  final WorkoutService _workoutService;

  PRService(this._workoutService);

  /// Gets the all-time max weight for a given exercise across all completed workouts.
  double getMaxWeight(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    double maxWeight = 0;
    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId == exerciseId) {
          for (final set in exercise.sets) {
            if (set.completed && set.weight > maxWeight) {
              maxWeight = set.weight;
            }
          }
        }
      }
    }
    return maxWeight;
  }

  /// Gets the all-time max reps at any weight for a given exercise.
  int getMaxReps(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    int maxReps = 0;
    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId == exerciseId) {
          for (final set in exercise.sets) {
            if (set.completed && set.reps > maxReps) {
              maxReps = set.reps;
            }
          }
        }
      }
    }
    return maxReps;
  }

  /// Gets the all-time max single-set volume (weight * reps).
  double getMaxVolume(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    double maxVolume = 0;
    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId == exerciseId) {
          for (final set in exercise.sets) {
            if (set.completed && set.volume > maxVolume) {
              maxVolume = set.volume;
            }
          }
        }
      }
    }
    return maxVolume;
  }

  /// Checks whether a given set is a PR. Returns true if the set beats
  /// any previous record (weight, reps, or volume).
  bool isPR(String exerciseId, WorkoutSet currentSet) {
    if (!currentSet.completed) return false;

    final maxWeight = getMaxWeight(exerciseId);
    final maxVolume = getMaxVolume(exerciseId);

    return currentSet.weight > maxWeight || currentSet.volume > maxVolume;
  }

  /// Returns historical max weight data points for progress charts.
  /// Each entry is {date, maxWeight} for workouts containing this exercise.
  List<Map<String, dynamic>> getProgressData(String exerciseId) {
    final workouts = _workoutService.getWorkoutsForExercise(exerciseId);
    workouts.sort((a, b) => a.date.compareTo(b.date));

    final data = <Map<String, dynamic>>[];
    for (final workout in workouts) {
      double maxWeight = 0;
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId == exerciseId) {
          for (final set in exercise.sets) {
            if (set.completed && set.weight > maxWeight) {
              maxWeight = set.weight;
            }
          }
        }
      }
      if (maxWeight > 0) {
        data.add({'date': workout.date, 'weight': maxWeight});
      }
    }
    return data;
  }
}
