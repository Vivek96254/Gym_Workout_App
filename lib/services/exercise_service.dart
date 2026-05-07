import 'package:hive/hive.dart';
import '../models/exercise.dart';
import '../data/exercise_dataset.dart';
import 'hive_service.dart';

/// Manages the exercise library: loading the built-in dataset, search, and filtering.
class ExerciseService {
  final Box<Exercise> _box = HiveService.getExercisesBox();

  /// Loads the built-in exercise dataset into Hive if not already present.
  Future<void> seedExercises() async {
    if (_box.isEmpty) {
      final exercises = getExerciseDataset();
      for (final exercise in exercises) {
        await _box.put(exercise.id, exercise);
      }
    }
  }

  List<Exercise> getAllExercises() {
    return _box.values.toList();
  }

  Exercise? getExerciseById(String id) {
    return _box.get(id);
  }

  /// Search exercises by name (case-insensitive substring match).
  List<Exercise> searchExercises(String query) {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where((e) => e.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Filter exercises by primary muscle group.
  List<Exercise> filterByMuscle(String muscle) {
    return _box.values
        .where((e) => e.primaryMuscle == muscle)
        .toList();
  }

  /// Combined search + filter. Both are optional.
  List<Exercise> searchAndFilter({String? query, String? muscle}) {
    var results = _box.values.toList();

    if (muscle != null && muscle.isNotEmpty) {
      results = results.where((e) => e.primaryMuscle == muscle).toList();
    }

    if (query != null && query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      results = results
          .where((e) => e.name.toLowerCase().contains(lowerQuery))
          .toList();
    }

    results.sort((a, b) => a.name.compareTo(b.name));
    return results;
  }

  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
  ];
}
