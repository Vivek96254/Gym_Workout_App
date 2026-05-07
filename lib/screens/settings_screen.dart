import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../services/hive_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _restDuration;

  @override
  void initState() {
    super.initState();
    final box = HiveService.getSettingsBox();
    _restDuration = box.get('restDuration', defaultValue: 90) as int;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Rest Timer section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'REST TIMER',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            title: const Text('Default Rest Duration'),
            subtitle: Text('${_restDuration}s'),
            trailing: SizedBox(
              width: 200,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _restDuration > 15
                        ? () => _updateRestDuration(_restDuration - 15)
                        : null,
                  ),
                  Text(
                    '${_restDuration}s',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: _restDuration < 600
                        ? () => _updateRestDuration(_restDuration + 15)
                        : null,
                  ),
                ],
              ),
            ),
          ),

          const Divider(),

          // Preset rest durations
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'QUICK PRESETS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [30, 60, 90, 120, 180, 300].map((seconds) {
                final isSelected = _restDuration == seconds;
                final label = seconds >= 60
                    ? '${seconds ~/ 60}m${seconds % 60 > 0 ? ' ${seconds % 60}s' : ''}'
                    : '${seconds}s';
                return ChoiceChip(
                  label: Text(label),
                  selected: isSelected,
                  onSelected: (_) => _updateRestDuration(seconds),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),
          const Divider(),

          // App info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'ABOUT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
                letterSpacing: 1,
              ),
            ),
          ),
          const ListTile(
            title: Text('Iron Log'),
            subtitle: Text('Gym Workout Tracker'),
            leading: Icon(Icons.fitness_center),
          ),
          const ListTile(
            title: Text('Version'),
            subtitle: Text('1.0.0'),
            leading: Icon(Icons.info_outline),
          ),
          ListTile(
            title: const Text('Data Storage'),
            subtitle: const Text('All data stored locally on device'),
            leading: const Icon(Icons.storage),
            trailing: Icon(Icons.check_circle,
                color: Colors.green.shade400, size: 20),
          ),
          const ListTile(
            title: Text('No Account Required'),
            subtitle: Text('Fully offline, no login needed'),
            leading: Icon(Icons.wifi_off),
          ),
        ],
      ),
    );
  }

  void _updateRestDuration(int seconds) {
    setState(() => _restDuration = seconds);
    HiveService.getSettingsBox().put('restDuration', seconds);
    context.read<WorkoutProvider>().setDefaultRestDuration(seconds);
  }
}
