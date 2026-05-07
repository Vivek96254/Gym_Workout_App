import 'package:hive/hive.dart';

part 'exercise.g.dart';

@HiveType(typeId: 0)
class Exercise extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String primaryMuscle;

  @HiveField(3)
  final List<String> secondaryMuscles;

  @HiveField(4)
  final String equipment;

  @HiveField(5)
  final List<String> instructions;

  Exercise({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.instructions,
  });

  Exercise copyWith({
    String? id,
    String? name,
    String? primaryMuscle,
    List<String>? secondaryMuscles,
    String? equipment,
    List<String>? instructions,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipment: equipment ?? this.equipment,
      instructions: instructions ?? this.instructions,
    );
  }
}
