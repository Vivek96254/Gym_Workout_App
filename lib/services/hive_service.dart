import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../models/workout_set.dart';

/// Centralized Hive initialization and box access.
/// Registers all type adapters and opens required boxes on app startup.
class HiveService {
  static const String exercisesBox = 'exercises';
  static const String workoutsBox = 'workouts';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ExerciseAdapter());
    Hive.registerAdapter(WorkoutSetAdapter());
    Hive.registerAdapter(WorkoutExerciseAdapter());
    Hive.registerAdapter(WorkoutAdapter());

    await Hive.openBox<Exercise>(exercisesBox);
    await Hive.openBox<Workout>(workoutsBox);
    await Hive.openBox(settingsBox);
  }

  static Box<Exercise> getExercisesBox() => Hive.box<Exercise>(exercisesBox);
  static Box<Workout> getWorkoutsBox() => Hive.box<Workout>(workoutsBox);
  static Box getSettingsBox() => Hive.box(settingsBox);
}
