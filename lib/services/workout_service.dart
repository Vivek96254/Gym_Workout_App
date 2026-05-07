import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/workout.dart';
import 'hive_service.dart';

/// CRUD operations for workouts using Hive persistence.
/// Extends ChangeNotifier so UI screens can watch for changes and rebuild
/// whenever a workout is saved or deleted.
class WorkoutService extends ChangeNotifier {
  final Box<Workout> _box = HiveService.getWorkoutsBox();

  Future<void> saveWorkout(Workout workout) async {
    workout.recalculateVolume();
    await _box.put(workout.id, workout);
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Workout? getWorkout(String id) {
    return _box.get(id);
  }

  /// Returns all workouts sorted by date (most recent first).
  List<Workout> getAllWorkouts() {
    final workouts = _box.values.toList();
    workouts.sort((a, b) => b.date.compareTo(a.date));
    return workouts;
  }

  /// Returns all workouts that contain the given exercise.
  List<Workout> getWorkoutsForExercise(String exerciseId) {
    return _box.values
        .where((w) => w.exercises.any((e) => e.exerciseId == exerciseId))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ── Aggregation helpers ────────────────────────────────────────

  /// Total volume across all workouts ever recorded.
  double getTotalVolume() {
    return _box.values.fold(0.0, (sum, w) => sum + w.totalVolume);
  }

  /// Returns volume per workout session as (date, volume) pairs, sorted chronologically.
  List<Map<String, dynamic>> getVolumePerWorkout() {
    final workouts = getAllWorkouts().reversed.toList();
    return workouts.map((w) {
      return {'date': w.date, 'volume': w.totalVolume};
    }).toList();
  }

  /// Returns weekly workout counts for the last N weeks (default 12).
  /// Each entry is {weekLabel, count, weekStart}.
  List<Map<String, dynamic>> getWeeklyFrequency({int weeks = 12}) {
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];

    for (int i = weeks - 1; i >= 0; i--) {
      final weekStart = _startOfWeek(now.subtract(Duration(days: 7 * i)));
      final weekEnd = weekStart.add(const Duration(days: 7));

      final count = _box.values.where((w) {
        return !w.date.isBefore(weekStart) && w.date.isBefore(weekEnd);
      }).length;

      final label = '${weekStart.month}/${weekStart.day}';
      result.add({'label': label, 'count': count, 'weekStart': weekStart});
    }

    return result;
  }

  DateTime _startOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    final monday = date.subtract(Duration(days: daysFromMonday));
    return DateTime(monday.year, monday.month, monday.day);
  }
}
