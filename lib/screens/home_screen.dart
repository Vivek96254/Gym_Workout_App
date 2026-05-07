import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../services/workout_service.dart';
import '../widgets/workout_card.dart';
import 'workout_session_screen.dart';
import 'workout_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // watch both so we rebuild on workout data changes AND active workout state
    final workoutService = context.watch<WorkoutService>();
    final workoutProvider = context.watch<WorkoutProvider>();
    final recentWorkouts = workoutService.getAllWorkouts().take(5).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text(
              'Iron Log',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Active workout banner
                  if (workoutProvider.hasActiveWorkout) ...[
                    _ActiveWorkoutBanner(workoutProvider: workoutProvider),
                    const SizedBox(height: 16),
                  ],

                  // Start workout button
                  if (!workoutProvider.hasActiveWorkout)
                    SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        onPressed: () => _startWorkout(context),
                        icon: const Icon(Icons.play_arrow_rounded, size: 28),
                        label: const Text(
                          'Start Workout',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 28),

                  // Quick stats
                  _QuickStats(workouts: workoutService.getAllWorkouts()),

                  const SizedBox(height: 28),

                  // Recent workouts
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Workouts',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (recentWorkouts.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No workouts yet',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Start your first workout to see it here',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final workout = recentWorkouts[index];
                  return WorkoutCard(
                    workout: workout,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            WorkoutDetailScreen(workout: workout),
                      ),
                    ),
                  );
                },
                childCount: recentWorkouts.length,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  void _startWorkout(BuildContext context) {
    final provider = context.read<WorkoutProvider>();
    provider.startWorkout();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutSessionScreen()),
    );
  }
}

class _ActiveWorkoutBanner extends StatelessWidget {
  final WorkoutProvider workoutProvider;

  const _ActiveWorkoutBanner({required this.workoutProvider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final elapsed = workoutProvider.elapsedSeconds;
    final minutes = elapsed ~/ 60;
    final seconds = elapsed % 60;

    return Card(
      color: theme.colorScheme.primary.withAlpha(30),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const WorkoutSessionScreen()),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.play_circle_filled,
                  color: theme.colorScheme.primary, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workoutProvider.activeWorkout?.name ?? 'Workout',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      '${minutes}m ${seconds}s • ${workoutProvider.activeWorkout?.exercises.length ?? 0} exercises',
                      style: TextStyle(color: Colors.grey[400], fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStats extends StatelessWidget {
  final List workouts;

  const _QuickStats({required this.workouts});

  @override
  Widget build(BuildContext context) {
    final thisWeek = workouts.where((w) {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      return w.date.isAfter(DateTime(weekStart.year, weekStart.month, weekStart.day));
    }).length;

    final thisMonth = workouts.where((w) {
      final now = DateTime.now();
      return w.date.month == now.month && w.date.year == now.year;
    }).length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.calendar_today,
            value: '$thisWeek',
            label: 'This Week',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.date_range,
            value: '$thisMonth',
            label: 'This Month',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.emoji_events,
            value: '${workouts.length}',
            label: 'Total',
            color: Colors.orange,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}
