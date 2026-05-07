import 'package:hive/hive.dart';
import 'workout_set.dart';

part 'workout_exercise.g.dart';

@HiveType(typeId: 2)
class WorkoutExercise extends HiveObject {
  @HiveField(0)
  final String exerciseId;

  @HiveField(1)
  final String exerciseName;

  @HiveField(2)
  List<WorkoutSet> sets;

  WorkoutExercise({
    required this.exerciseId,
    required this.exerciseName,
    List<WorkoutSet>? sets,
  }) : sets = sets ?? [WorkoutSet(weight: 0, reps: 0)];

  double get totalVolume {
    return sets
        .where((s) => s.completed)
        .fold(0.0, (sum, s) => sum + s.volume);
  }

  int get completedSets => sets.where((s) => s.completed).length;
}
