import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../models/workout_set.dart';
import '../services/workout_service.dart';
import '../services/pr_service.dart';
import '../services/progression_service.dart';

/// Central state manager for the active workout session.
/// Tracks exercises, sets, timer, and handles saving.
class WorkoutProvider extends ChangeNotifier {
  final WorkoutService workoutService;
  final PRService prService;
  final ProgressionService progressionService;

  WorkoutProvider({
    required this.workoutService,
    required this.prService,
    required this.progressionService,
  });

  Workout? _activeWorkout;
  DateTime? _startTime;
  Timer? _durationTimer;

  // Rest timer state
  Timer? _restTimer;
  int _restRemaining = 0;
  bool _restRunning = false;
  int _defaultRestSeconds = 90;

  Workout? get activeWorkout => _activeWorkout;
  bool get hasActiveWorkout => _activeWorkout != null;
  int get restRemaining => _restRemaining;
  bool get restRunning => _restRunning;
  int get defaultRestSeconds => _defaultRestSeconds;

  int get elapsedSeconds {
    if (_startTime == null) return 0;
    return DateTime.now().difference(_startTime!).inSeconds;
  }

  void startWorkout({String name = 'Workout'}) {
    _activeWorkout = Workout(
      id: const Uuid().v4(),
      date: DateTime.now(),
      name: name,
    );
    _startTime = DateTime.now();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
    notifyListeners();
  }

  void updateWorkoutName(String name) {
    _activeWorkout?.name = name;
    notifyListeners();
  }

  void addExercise(String exerciseId, String exerciseName) {
    if (_activeWorkout == null) return;

    final suggestedWeight = progressionService.getSuggestedWeight(exerciseId);
    final lastReps = progressionService.getLastReps(exerciseId);
    final defaultWeight = suggestedWeight ?? 0;
    final defaultReps = lastReps ?? 0;

    _activeWorkout!.exercises.add(
      WorkoutExercise(
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        sets: [WorkoutSet(weight: defaultWeight, reps: defaultReps)],
      ),
    );
    notifyListeners();
  }

  void removeExercise(int index) {
    if (_activeWorkout == null) return;
    _activeWorkout!.exercises.removeAt(index);
    notifyListeners();
  }

  void addSet(int exerciseIndex) {
    if (_activeWorkout == null) return;
    final exercise = _activeWorkout!.exercises[exerciseIndex];
    final lastSet = exercise.sets.isNotEmpty ? exercise.sets.last : null;
    exercise.sets.add(WorkoutSet(
      weight: lastSet?.weight ?? 0,
      reps: lastSet?.reps ?? 0,
    ));
    notifyListeners();
  }

  void removeSet(int exerciseIndex, int setIndex) {
    if (_activeWorkout == null) return;
    final exercise = _activeWorkout!.exercises[exerciseIndex];
    if (exercise.sets.length > 1) {
      exercise.sets.removeAt(setIndex);
      notifyListeners();
    }
  }

  void updateSet(int exerciseIndex, int setIndex,
      {double? weight, int? reps}) {
    if (_activeWorkout == null) return;
    final set = _activeWorkout!.exercises[exerciseIndex].sets[setIndex];
    if (weight != null) set.weight = weight;
    if (reps != null) set.reps = reps;
    notifyListeners();
  }

  void toggleSetCompleted(int exerciseIndex, int setIndex) {
    if (_activeWorkout == null) return;
    final exercise = _activeWorkout!.exercises[exerciseIndex];
    final set = exercise.sets[setIndex];
    set.completed = !set.completed;

    if (set.completed) {
      // Check for PR when completing a set
      set.isPR = prService.isPR(exercise.exerciseId, set);
      // Auto-start rest timer
      startRestTimer();
    }

    notifyListeners();
  }

  // ── Rest Timer ──────────────────────────────────────────────────

  void setDefaultRestDuration(int seconds) {
    _defaultRestSeconds = seconds;
    notifyListeners();
  }

  void startRestTimer({int? seconds}) {
    _restTimer?.cancel();
    _restRemaining = seconds ?? _defaultRestSeconds;
    _restRunning = true;
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_restRemaining > 0) {
        _restRemaining--;
        notifyListeners();
      } else {
        _restTimer?.cancel();
        _restRunning = false;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void pauseRestTimer() {
    _restTimer?.cancel();
    _restRunning = false;
    notifyListeners();
  }

  void resumeRestTimer() {
    if (_restRemaining > 0) {
      _restRunning = true;
      _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_restRemaining > 0) {
          _restRemaining--;
          notifyListeners();
        } else {
          _restTimer?.cancel();
          _restRunning = false;
          notifyListeners();
        }
      });
      notifyListeners();
    }
  }

  void resetRestTimer() {
    _restTimer?.cancel();
    _restRemaining = _defaultRestSeconds;
    _restRunning = false;
    notifyListeners();
  }

  void dismissRestTimer() {
    _restTimer?.cancel();
    _restRemaining = 0;
    _restRunning = false;
    notifyListeners();
  }

  // ── Finish / Cancel ─────────────────────────────────────────────

  Future<Workout?> finishWorkout() async {
    if (_activeWorkout == null) return null;

    _activeWorkout!.durationSeconds = elapsedSeconds;
    _activeWorkout!.recalculateVolume();

    await workoutService.saveWorkout(_activeWorkout!);

    final completed = _activeWorkout;
    _cleanup();
    return completed;
  }

  void cancelWorkout() {
    _cleanup();
  }

  void _cleanup() {
    _durationTimer?.cancel();
    _restTimer?.cancel();
    _activeWorkout = null;
    _startTime = null;
    _restRemaining = 0;
    _restRunning = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }
}
