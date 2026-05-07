import 'package:hive/hive.dart';

part 'workout_set.g.dart';

@HiveType(typeId: 1)
class WorkoutSet extends HiveObject {
  @HiveField(0)
  double weight;

  @HiveField(1)
  int reps;

  @HiveField(2)
  bool completed;

  @HiveField(3)
  bool isPR;

  WorkoutSet({
    required this.weight,
    required this.reps,
    this.completed = false,
    this.isPR = false,
  });

  double get volume => weight * reps;

  WorkoutSet copyWith({
    double? weight,
    int? reps,
    bool? completed,
    bool? isPR,
  }) {
    return WorkoutSet(
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      completed: completed ?? this.completed,
      isPR: isPR ?? this.isPR,
    );
  }
}
