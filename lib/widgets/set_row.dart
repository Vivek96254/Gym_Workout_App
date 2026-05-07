import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/workout_set.dart';

/// A single set row during workout logging.
/// Shows set number, weight input, reps input, completion toggle, and PR badge.
class SetRow extends StatelessWidget {
  final int setNumber;
  final WorkoutSet workoutSet;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final VoidCallback onToggleCompleted;
  final VoidCallback? onDelete;

  const SetRow({
    super.key,
    required this.setNumber,
    required this.workoutSet,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onToggleCompleted,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = workoutSet.completed;

    return Dismissible(
      key: ValueKey('set_${setNumber}_${workoutSet.hashCode}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade900,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCompleted
              ? theme.colorScheme.primary.withAlpha(20)
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade800, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            // Set number
            SizedBox(
              width: 36,
              child: Text(
                '$setNumber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isCompleted ? theme.colorScheme.primary : Colors.grey,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Weight input
            Expanded(
              child: _NumberInput(
                value: workoutSet.weight,
                suffix: 'kg',
                isDecimal: true,
                enabled: !isCompleted,
                onChanged: (val) => onWeightChanged(val.toDouble()),
              ),
            ),

            const SizedBox(width: 8),

            // Reps input
            Expanded(
              child: _NumberInput(
                value: workoutSet.reps.toDouble(),
                suffix: 'reps',
                isDecimal: false,
                enabled: !isCompleted,
                onChanged: (val) => onRepsChanged(val.toInt()),
              ),
            ),

            const SizedBox(width: 8),

            // PR badge
            if (workoutSet.isPR)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'PR',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),

            // Complete toggle
            IconButton(
              onPressed: onToggleCompleted,
              icon: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? theme.colorScheme.primary : Colors.grey,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberInput extends StatefulWidget {
  final double value;
  final String suffix;
  final bool isDecimal;
  final bool enabled;
  final ValueChanged<num> onChanged;

  const _NumberInput({
    required this.value,
    required this.suffix,
    required this.isDecimal,
    required this.enabled,
    required this.onChanged,
  });

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatValue(widget.value));
  }

  @override
  void didUpdateWidget(_NumberInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newText = _formatValue(widget.value);
    if (_controller.text != newText && !_controller.text.endsWith('.')) {
      _controller.text = newText;
    }
  }

  String _formatValue(double value) {
    if (widget.isDecimal) {
      return value == value.roundToDouble()
          ? value.toInt().toString()
          : value.toStringAsFixed(1);
    }
    return value.toInt().toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      keyboardType: TextInputType.numberWithOptions(decimal: widget.isDecimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          widget.isDecimal ? RegExp(r'[\d.]') : RegExp(r'\d'),
        ),
      ],
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        suffixText: widget.suffix,
        suffixStyle: TextStyle(fontSize: 12, color: Colors.grey[500]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        filled: true,
        fillColor: Colors.grey.shade900,
        isDense: true,
      ),
      onChanged: (val) {
        final parsed = widget.isDecimal
            ? double.tryParse(val) ?? 0.0
            : (int.tryParse(val) ?? 0);
        widget.onChanged(parsed);
      },
    );
  }
}
