import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class CustomProgramBuilderScreen extends StatefulWidget {
  final List<ExerciseItem> allExercises;

  const CustomProgramBuilderScreen({super.key, required this.allExercises});

  @override
  State<CustomProgramBuilderScreen> createState() => _CustomProgramBuilderScreenState();
}

class _CustomProgramBuilderScreenState extends State<CustomProgramBuilderScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final List<ExerciseItem> _selected = [];
  int _setsPerExercise = 5;
  int _restSeconds = 45;
  String _search = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  int get _totalSets => _selected.length * _setsPerExercise;

  int get _estimatedMinutes {
    if (_selected.isEmpty) return 0;
    final workAndRest = _totalSets * (45 + _restSeconds);
    final swaps = (_selected.length - 1) * 90;
    return ((300 + workAndRest + swaps) / 60).ceil();
  }

  int get _recommendedWaterMl {
    if (_selected.isEmpty) return 0;
    final raw = AppState.instance.weightKg * 9.5 * (_estimatedMinutes / 60.0);
    return ((raw / 50).round() * 50).clamp(400, 1500);
  }

  @override
  Widget build(BuildContext context) {
    final matches = widget.allExercises
        .where((e) => _search.isEmpty || e.name.toLowerCase().contains(_search.toLowerCase()))
        .take(30)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F14),
        title: const Text('Custom Program Builder'),
      ),
      body: Column(
        children: [
          _buildStickyCalculator(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Program Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StepperBox(
                        label: 'Sets / Ex',
                        value: '$_setsPerExercise',
                        onMinus: () => setState(() => _setsPerExercise = (_setsPerExercise - 1).clamp(1, 8)),
                        onPlus: () => setState(() => _setsPerExercise = (_setsPerExercise + 1).clamp(1, 8)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StepperBox(
                        label: 'Rest (sec)',
                        value: '${_restSeconds}s',
                        onMinus: () => setState(() => _restSeconds = (_restSeconds - 15).clamp(30, 180)),
                        onPlus: () => setState(() => _restSeconds = (_restSeconds + 15).clamp(30, 180)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search 1324+ exercises...',
                    prefixIcon: Icon(Icons.search_rounded),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 12),
                ...matches.map((ex) {
                  final isAdded = _selected.any((s) => s.id == ex.id);
                  return CheckboxListTile(
                    activeColor: AppTheme.primaryColor,
                    value: isAdded,
                    title: Text(ex.name),
                    subtitle: Text('${ex.muscleGroup} • ${ex.equipment.join(", ")}'),
                    onChanged: (val) {
                      HapticFeedback.lightImpact();
                      setState(() {
                        if (val == true) {
                          _selected.add(ex);
                        } else {
                          _selected.removeWhere((s) => s.id == ex.id);
                        }
                      });
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty || _selected.isEmpty) return;
            await AppState.instance.addCustomPlan(name, _selected.map((e) => e.id).toList());
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Save Custom Program', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildStickyCalculator() {
    final overtraining = _totalSets > 24;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF161922),
        border: Border(bottom: BorderSide(color: Color(0xFF252A37))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _CalcStat(label: 'Time', value: '~$_estimatedMinutes min', color: const Color(0xFF29B6F6)),
          _CalcStat(label: 'Water', value: '$_recommendedWaterMl ml', color: const Color(0xFF29B6F6)),
          _CalcStat(
            label: 'Volume',
            value: '$_totalSets sets',
            color: overtraining ? const Color(0xFFFFAB00) : AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}

class _CalcStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CalcStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
      ],
    );
  }
}

class _StepperBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _StepperBox({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
          Row(
            children: [
              IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_rounded, size: 18)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()])),
              IconButton(onPressed: onPlus, icon: const Icon(Icons.add_rounded, size: 18)),
            ],
          ),
        ],
      ),
    );
  }
}
