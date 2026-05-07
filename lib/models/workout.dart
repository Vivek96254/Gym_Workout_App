import 'package:hive/hive.dart';
import 'workout_exercise.dart';

part 'workout.g.dart';

@HiveType(typeId: 3)
class Workout extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  String name;

  @HiveField(3)
  List<WorkoutExercise> exercises;

  @HiveField(4)
  double totalVolume;

  @HiveField(5)
  int durationSeconds;

  Workout({
    required this.id,
    required this.date,
    required this.name,
    List<WorkoutExercise>? exercises,
    this.totalVolume = 0,
    this.durationSeconds = 0,
  }) : exercises = exercises ?? [];

  void recalculateVolume() {
    totalVolume = exercises.fold(0.0, (sum, e) => sum + e.totalVolume);
  }

  String get formattedDuration {
    final hours = durationSeconds ~/ 3600;
    final minutes = (durationSeconds % 3600) ~/ 60;
    final seconds = durationSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m ${seconds}s';
  }

  int get totalSets {
    return exercises.fold(0, (sum, e) => sum + e.completedSets);
  }
}
