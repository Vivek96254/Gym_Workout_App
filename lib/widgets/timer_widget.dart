import 'package:flutter/material.dart';

/// Prominent rest timer overlay displayed during workouts.
/// Shows countdown, pause/resume, reset, and +/- time adjustment.
class TimerWidget extends StatelessWidget {
  final int secondsRemaining;
  final bool isRunning;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onReset;
  final VoidCallback onDismiss;
  final ValueChanged<int> onAdjust;

  const TimerWidget({
    super.key,
    required this.secondsRemaining,
    required this.isRunning,
    required this.onPause,
    required this.onResume,
    required this.onReset,
    required this.onDismiss,
    required this.onAdjust,
  });

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withAlpha(30),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(80)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rest Timer',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(secondsRemaining),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // -15s
              _TimerButton(
                label: '-15s',
                onPressed: () => onAdjust(-15),
              ),
              const SizedBox(width: 8),
              // Pause/Resume
              FilledButton.icon(
                onPressed: isRunning ? onPause : onResume,
                icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(isRunning ? 'Pause' : 'Resume'),
              ),
              const SizedBox(width: 8),
              // +15s
              _TimerButton(
                label: '+15s',
                onPressed: () => onAdjust(15),
              ),
              const SizedBox(width: 8),
              // Reset
              _TimerButton(
                label: 'Reset',
                onPressed: onReset,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimerButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _TimerButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}
