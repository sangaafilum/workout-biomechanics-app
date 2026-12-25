import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class ActiveWorkoutSheet extends StatefulWidget {
  final ExerciseItem exercise;

  const ActiveWorkoutSheet({super.key, required this.exercise});

  @override
  State<ActiveWorkoutSheet> createState() => _ActiveWorkoutSheetState();
}

class _ActiveWorkoutSheetState extends State<ActiveWorkoutSheet> {
  final TextEditingController _weightController = TextEditingController(text: '40');
  final TextEditingController _repsController = TextEditingController(text: '10');
  final List<({double weight, int reps})> _loggedSets = [];

  int _restSeconds = 90;
  int _remainingSeconds = 90;
  Timer? _timer;
  bool _isRunning = false;
  String? _biomechXray;

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/data/biomechanics_rules.json').then((raw) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final key = widget.exercise.muscleGroup.toLowerCase();
      final rule = map[key] as Map<String, dynamic>?;
      if (rule != null && mounted) {
        setState(() {
          _biomechXray = '${rule['optimalAngle']}   ${rule['biophysicsNote']}';
        });
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _startTimer([int? seconds]) {
    _timer?.cancel();
    setState(() {
      if (seconds != null) {
        _restSeconds = seconds;
        _remainingSeconds = seconds;
      }
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        HapticFeedback.heavyImpact();
        if (mounted) {
          setState(() {
            _remainingSeconds = 0;
            _isRunning = false;
          });
        }
      } else if (mounted) {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _logSet() {
    final weight = double.tryParse(_weightController.text) ?? 0;
    final reps = int.tryParse(_repsController.text) ?? 0;
    if (reps <= 0) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _loggedSets.add((weight: weight, reps: reps));
    });
    AppState.instance.addLoggedSet(
      LoggedSet(
        exerciseName: widget.exercise.name,
        muscleGroup: widget.exercise.muscleGroup,
        weightKg: weight,
        reps: reps,
        timestamp: DateTime.now(),
      ),
    );
    _startTimer(_restSeconds);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.exercise.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (AppState.instance.getSuggestedNextTarget(widget.exercise.name) != null) ...[
            const SizedBox(height: 6),
            Text(
              'Auto-Progression Target: ${AppState.instance.getSuggestedNextTarget(widget.exercise.name)}',
              style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
          if (_biomechXray != null) ...[
            const SizedBox(height: 6),
            Text(
              'X-Ray: $_biomechXray',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Reps', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                onPressed: _logSet,
                child: const Text('Log Set'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Timer: $_remainingSeconds s',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
                Row(
                  children: [
                    TextButton(onPressed: () => _startTimer(300), child: const Text('Warmup')),
                    TextButton(onPressed: () => _startTimer(45), child: const Text('45s')),
                    TextButton(onPressed: () => _startTimer(180), child: const Text('3m')),
                    IconButton(
                      onPressed: _isRunning ? _stopTimer : () => _startTimer(),
                      icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_loggedSets.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Logged Sets:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            ..._loggedSets.asMap().entries.map(
                  (entry) => Text(
                    'Set ${entry.key + 1}: ${entry.value.weight} kg x ${entry.value.reps} reps',
                    style: TextStyle(color: Colors.grey[300]),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
