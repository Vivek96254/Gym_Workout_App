import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../services/exercise_service.dart';
import '../widgets/exercise_tile.dart';
import 'exercise_detail_screen.dart';

/// Browseable exercise library with search and muscle group filtering.
class ExerciseLibraryScreen extends StatefulWidget {
  /// When true, tapping an exercise returns it via Navigator.pop instead of navigating to detail.
  final bool pickMode;

  const ExerciseLibraryScreen({super.key, this.pickMode = false});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final ExerciseService _exerciseService = ExerciseService();
  final TextEditingController _searchController = TextEditingController();
  String? _selectedMuscle;
  List<Exercise> _exercises = [];

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  void _loadExercises() {
    setState(() {
      _exercises = _exerciseService.searchAndFilter(
        query: _searchController.text,
        muscle: _selectedMuscle,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.pickMode
          ? AppBar(title: const Text('Add Exercise'))
          : null,
      body: Column(
        children: [
          if (!widget.pickMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Exercises',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _loadExercises(),
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadExercises();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade900,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Muscle group filter chips
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedMuscle == null,
                    onSelected: (_) {
                      setState(() => _selectedMuscle = null);
                      _loadExercises();
                    },
                  ),
                ),
                ...ExerciseService.muscleGroups.map((muscle) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(muscle),
                        selected: _selectedMuscle == muscle,
                        onSelected: (_) {
                          setState(() {
                            _selectedMuscle =
                                _selectedMuscle == muscle ? null : muscle;
                          });
                          _loadExercises();
                        },
                      ),
                    )),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_exercises.length} exercises',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ),
          ),

          const SizedBox(height: 4),

          // Exercise list
          Expanded(
            child: ListView.builder(
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                final exercise = _exercises[index];
                return ExerciseTile(
                  exercise: exercise,
                  onTap: () {
                    if (widget.pickMode) {
                      Navigator.pop(context, exercise);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ExerciseDetailScreen(exercise: exercise),
                        ),
                      );
                    }
                  },
                  trailing: widget.pickMode
                      ? const Icon(Icons.add_circle_outline,
                          color: Colors.green)
                      : const Icon(Icons.chevron_right, color: Colors.grey),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
