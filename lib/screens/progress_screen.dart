import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../services/exercise_service.dart';
import '../services/pr_service.dart';
import '../services/workout_service.dart';
import '../widgets/exercise_tile.dart';

/// Progress tracking screen with summary cards, per-exercise charts,
/// workout volume history, and weekly frequency.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final ExerciseService _exerciseService = ExerciseService();
  Exercise? _selectedExercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // watch so the screen rebuilds when workouts change
    final workoutService = context.watch<WorkoutService>();
    final prService = context.read<PRService>();

    final allWorkouts = workoutService.getAllWorkouts();
    final allExercises = _exerciseService.getAllExercises();
    final exercisesWithData = allExercises.where((e) {
      return workoutService.getWorkoutsForExercise(e.id).isNotEmpty;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    // Reset selection if the selected exercise no longer has data
    if (_selectedExercise != null &&
        !exercisesWithData.any((e) => e.id == _selectedExercise!.id)) {
      _selectedExercise = null;
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text(
              'Progress',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (allWorkouts.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No progress data yet',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Complete workouts to track your progress',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // ── Summary Cards ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _SummaryRow(workoutService: workoutService),
              ),
            ),

            // ── Weekly Workout Frequency ─────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  'Weekly Workout Frequency',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: SizedBox(
                  height: 180,
                  child: _WeeklyFrequencyChart(
                    data: workoutService.getWeeklyFrequency(),
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),

            // ── Workout Volume Over Time ─────────────────────────────
            if (allWorkouts.length >= 2) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Text(
                    'Workout Volume Over Time',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SizedBox(
                    height: 200,
                    child: _VolumeChart(
                      data: workoutService.getVolumePerWorkout(),
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            ],

            // ── Exercise Strength Chart ──────────────────────────────
            if (exercisesWithData.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Text(
                    'Exercise Strength',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedExercise?.id,
                    hint: const Text('Choose an exercise'),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade900,
                    ),
                    items: exercisesWithData.map((e) {
                      return DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name),
                      );
                    }).toList(),
                    onChanged: (id) {
                      setState(() {
                        _selectedExercise =
                            exercisesWithData.where((e) => e.id == id).firstOrNull;
                      });
                    },
                  ),
                ),
              ),
              if (_selectedExercise != null)
                SliverToBoxAdapter(
                  child: _ExerciseProgress(
                    exercise: _selectedExercise!,
                    prService: prService,
                  ),
                ),
            ],

            // ── All Tracked Exercises ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'All Tracked Exercises',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final exercise = exercisesWithData[index];
                  final maxWeight = prService.getMaxWeight(exercise.id);
                  return ExerciseTile(
                    exercise: exercise,
                    trailing: Text(
                      '${maxWeight.toStringAsFixed(1)} kg',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedExercise = exercise);
                    },
                  );
                },
                childCount: exercisesWithData.length,
              ),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Summary Row
// ═══════════════════════════════════════════════════════════════════════

class _SummaryRow extends StatelessWidget {
  final WorkoutService workoutService;

  const _SummaryRow({required this.workoutService});

  @override
  Widget build(BuildContext context) {
    final allWorkouts = workoutService.getAllWorkouts();
    final totalVolume = workoutService.getTotalVolume();

    final thisWeek = allWorkouts.where((w) {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      return w.date.isAfter(
          DateTime(weekStart.year, weekStart.month, weekStart.day));
    }).length;

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.emoji_events,
            value: '${allWorkouts.length}',
            label: 'Total Workouts',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.monitor_weight_outlined,
            value: _formatVolume(totalVolume),
            label: 'Total Volume',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.calendar_today,
            value: '$thisWeek',
            label: 'This Week',
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  String _formatVolume(double vol) {
    if (vol >= 1000) {
      return '${(vol / 1000).toStringAsFixed(1)}t';
    }
    return '${vol.toStringAsFixed(0)} kg';
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Weekly Frequency Bar Chart
// ═══════════════════════════════════════════════════════════════════════

class _WeeklyFrequencyChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final Color color;

  const _WeeklyFrequencyChart({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    final maxCount = data
        .map((d) => d['count'] as int)
        .fold(0, (a, b) => a > b ? a : b)
        .toDouble();
    final maxY = (maxCount + 1).clamp(3, double.infinity).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final count = data[groupIndex]['count'] as int;
              return BarTooltipItem(
                '$count workouts',
                const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value == value.roundToDouble() && value >= 0) {
                  return Text(
                    '${value.toInt()}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 10),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) {
                  return const SizedBox.shrink();
                }
                // Show every other label to avoid crowding
                if (data.length > 8 && idx % 2 != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    data[idx]['label'] as String,
                    style: TextStyle(color: Colors.grey[500], fontSize: 9),
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade800,
            strokeWidth: 0.5,
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: data.asMap().entries.map((entry) {
          final count = (entry.value['count'] as int).toDouble();
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: count,
                color: count > 0 ? color : Colors.grey.shade800,
                width: data.length > 8 ? 10 : 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Volume Bar Chart
// ═══════════════════════════════════════════════════════════════════════

class _VolumeChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final Color color;

  const _VolumeChart({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final volumes = data.map((d) => (d['volume'] as double)).toList();
    final maxVol = volumes.reduce((a, b) => a > b ? a : b);
    final maxY = maxVol * 1.15;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final vol = volumes[groupIndex];
              final date = data[groupIndex]['date'] as DateTime;
              return BarTooltipItem(
                '${vol.toStringAsFixed(0)} kg\n${date.day}/${date.month}',
                const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Text(
                  _formatVol(value),
                  style: TextStyle(color: Colors.grey[500], fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) {
                  return const SizedBox.shrink();
                }
                if (data.length > 10 && idx % 2 != 0) {
                  return const SizedBox.shrink();
                }
                final date = data[idx]['date'] as DateTime;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${date.day}/${date.month}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 9),
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade800,
            strokeWidth: 0.5,
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: data.asMap().entries.map((entry) {
          final vol = (entry.value['volume'] as double);
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: vol,
                color: color,
                width: data.length > 10 ? 8 : 14,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  String _formatVol(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}t';
    return v.toStringAsFixed(0);
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Exercise Strength Line Chart + PR stats
// ═══════════════════════════════════════════════════════════════════════

class _ExerciseProgress extends StatelessWidget {
  final Exercise exercise;
  final PRService prService;

  const _ExerciseProgress({
    required this.exercise,
    required this.prService,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressData = prService.getProgressData(exercise.id);
    final maxWeight = prService.getMaxWeight(exercise.id);
    final maxReps = prService.getMaxReps(exercise.id);
    final maxVolume = prService.getMaxVolume(exercise.id);
    final color =
        ExerciseTile.muscleColors[exercise.primaryMuscle] ??
            theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // PR Stats
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Max Weight',
                  value: '${maxWeight.toStringAsFixed(1)} kg',
                  color: Colors.amber,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Max Reps',
                  value: '$maxReps',
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Max Volume',
                  value: '${maxVolume.toStringAsFixed(0)} kg',
                  color: Colors.blue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Strength line chart
          if (progressData.length >= 2) ...[
            Text(
              'Weight Over Time',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: _buildStrengthChart(progressData, color),
            ),
          ] else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Need at least 2 workouts to show chart',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStrengthChart(
      List<Map<String, dynamic>> data, Color color) {
    final spots = data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), (entry.value['weight'] as double));
    }).toList();

    final yValues = spots.map((s) => s.y);
    final minY = yValues.reduce((a, b) => a < b ? a : b) * 0.9;
    final maxY = yValues.reduce((a, b) => a > b ? a : b) * 1.1;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: ((maxY - minY) / 4).clamp(1, double.infinity),
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade800,
            strokeWidth: 0.5,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()} kg',
                style: TextStyle(color: Colors.grey[500], fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) {
                  return const SizedBox.shrink();
                }
                if (data.length > 6 && idx % 2 != 0 && idx != data.length - 1) {
                  return const SizedBox.shrink();
                }
                final date = data[idx]['date'] as DateTime;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${date.day}/${date.month}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 9),
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (spots.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, xPercentage, bar, index) =>
                  FlDotCirclePainter(
                radius: 4,
                color: color,
                strokeColor: Colors.white,
                strokeWidth: 1.5,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: color.withAlpha(30),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt();
                final date = data[idx]['date'] as DateTime;
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(1)} kg\n${date.day}/${date.month}',
                  const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}
