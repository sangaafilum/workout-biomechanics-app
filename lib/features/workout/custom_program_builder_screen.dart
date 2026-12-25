import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class CustomExerciseConfig {
  final ExerciseItem exercise;
  int sets;
  int restSeconds;
  bool supersetWithNext;

  CustomExerciseConfig({
    required this.exercise,
    this.sets = 4,
    this.restSeconds = 60,
    this.supersetWithNext = false,
  });
}

class CustomProgramBuilderScreen extends StatefulWidget {
  final List<ExerciseItem> allExercises;

  const CustomProgramBuilderScreen({super.key, required this.allExercises});

  @override
  State<CustomProgramBuilderScreen> createState() => _CustomProgramBuilderScreenState();
}

class _CustomProgramBuilderScreenState extends State<CustomProgramBuilderScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final List<CustomExerciseConfig> _selected = [];
  String _search = '';
  String _selectedMuscleTag = 'All';
  String _selectedEquipmentTag = 'All Equipment';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  int get _totalSets => _selected.fold<int>(0, (s, e) => s + e.sets);

  int get _estimatedMinutes {
    if (_selected.isEmpty) return 0;
    int sec = 300;
    for (int i = 0; i < _selected.length; i++) {
      final item = _selected[i];
      sec += item.sets * 45 + (item.sets - 1) * item.restSeconds;
      if (i < _selected.length - 1) {
        sec += item.supersetWithNext ? 15 : 90;
      }
    }
    return (sec / 60).ceil();
  }

  int get _recommendedWaterMl {
    if (_selected.isEmpty) return 0;
    final raw = AppState.instance.weightKg * 9.5 * (_estimatedMinutes / 60.0);
    return ((raw / 50).round() * 50).clamp(400, 1500);
  }

  bool _matchesMuscle(ExerciseItem ex, String tag) {
    if (tag == 'All') return true;
    final m = ex.muscleGroup.toLowerCase();
    final n = ex.name.toLowerCase();
    switch (tag) {
      case 'Chest':
        return m.contains('chest');
      case 'Lats & Upper Back':
        return m.contains('back');
      case 'Quads':
        return m.contains('upper legs') && !n.contains('glute') && !n.contains('hip') && !n.contains('curl');
      case 'Hamstrings & Glutes':
        return m.contains('upper legs') && (n.contains('glute') || n.contains('hip') || n.contains('curl') || n.contains('deadlift'));
      case 'Calves':
        return m.contains('lower legs');
      case 'Shoulders':
        return m.contains('shoulder');
      case 'Biceps':
        return m.contains('upper arms') && (n.contains('bicep') || n.contains('curl'));
      case 'Triceps':
        return m.contains('upper arms') && (n.contains('tricep') || n.contains('pushdown') || n.contains('extension') || n.contains('dip'));
      case 'Forearms':
        return m.contains('lower arms');
      case 'Abs & Waist':
        return m.contains('waist');
      case 'Cardio':
        return m.contains('cardio');
      default:
        return true;
    }
  }

  bool _matchesEquipment(ExerciseItem ex, String eqTag) {
    if (eqTag == 'All Equipment') return true;
    final eq = ex.equipment.join(' ').toLowerCase();
    return eq.contains(eqTag.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    const muscleTags = ['All', 'Chest', 'Lats & Upper Back', 'Quads', 'Hamstrings & Glutes', 'Calves', 'Shoulders', 'Biceps', 'Triceps', 'Forearms', 'Abs & Waist', 'Cardio'];
    const eqTags = ['All Equipment', 'Barbell', 'Dumbbell', 'Cable', 'Machine', 'Body Weight'];
    final matches = widget.allExercises
        .where((e) =>
            _matchesMuscle(e, _selectedMuscleTag) &&
            _matchesEquipment(e, _selectedEquipmentTag) &&
            (_search.isEmpty || e.name.toLowerCase().contains(_search.toLowerCase())))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0C0E),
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
                if (_selected.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Selected Exercises (Drag to Reorder)', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                  const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: eqTags.map((tag) {
                      final selected = _selectedEquipmentTag == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          selectedColor: const Color(0xFFA78BFA).withValues(alpha: 0.25),
                          onSelected: (_) => setState(() => _selectedEquipmentTag = tag),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Found: ${matches.length} exercises', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                const SizedBox(height: 8),
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _selected.length,
                    onReorder: (oldIdx, newIdx) {
                      setState(() {
                        if (newIdx > oldIdx) newIdx--;
                        final item = _selected.removeAt(oldIdx);
                        _selected.insert(newIdx, item);
                      });
                    },
                    itemBuilder: (context, idx) {
                      final cfg = _selected[idx];
                      return Container(
                        key: ValueKey(cfg.exercise.id),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16181D),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF252A37)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.drag_handle_rounded, color: Colors.grey),
                                const SizedBox(width: 8),
                                Expanded(child: Text(cfg.exercise.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18, color: Colors.redAccent),
                                  onPressed: () => setState(() => _selected.removeAt(idx)),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text('Sets: ${cfg.sets}', style: const TextStyle(fontSize: 12)),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 18),
                                  onPressed: () => setState(() => cfg.sets = (cfg.sets - 1).clamp(1, 8)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 18),
                                  onPressed: () => setState(() => cfg.sets = (cfg.sets + 1).clamp(1, 8)),
                                ),
                                const Spacer(),
                                Text('Rest: ${cfg.restSeconds}s', style: const TextStyle(fontSize: 12)),
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 18),
                                  onPressed: () => setState(() => cfg.restSeconds = (cfg.restSeconds - 15).clamp(30, 180)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 18),
                                  onPressed: () => setState(() => cfg.restSeconds = (cfg.restSeconds + 15).clamp(30, 180)),
                                ),
                              ],
                            ),
                            SwitchListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Superset with next (15s transition)', style: TextStyle(fontSize: 12)),
                              value: cfg.supersetWithNext,
                              activeColor: const Color(0xFFA78BFA),
                              onChanged: (v) => setState(() => cfg.supersetWithNext = v),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search 1324+ exercises...',
                    prefixIcon: Icon(Icons.search_rounded),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: eqTags.map((tag) {
                      final selected = _selectedEquipmentTag == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          selectedColor: const Color(0xFFA78BFA).withValues(alpha: 0.25),
                          onSelected: (_) => setState(() => _selectedEquipmentTag = tag),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Found: ${matches.length} exercises', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: muscleTags.map((tag) {
                      final selected = _selectedMuscleTag == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                          onSelected: (_) => setState(() => _selectedMuscleTag = tag),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: eqTags.map((tag) {
                      final selected = _selectedEquipmentTag == tag;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 12)),
                          selected: selected,
                          selectedColor: const Color(0xFFA78BFA).withValues(alpha: 0.25),
                          onSelected: (_) => setState(() => _selectedEquipmentTag = tag),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Found: ${matches.length} exercises', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                const SizedBox(height: 8),
                ...matches.map((ex) {
                  final isAdded = _selected.any((s) => s.exercise.id == ex.id);
                  return ListTile(
                    leading: ex.imageUrls.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(ex.imageUrls.first, width: 44, height: 44, fit: BoxFit.cover),
                          )
                        : const Icon(Icons.fitness_center_rounded),
                    title: Text(ex.name),
                    subtitle: Text('${ex.muscleGroup}   ${ex.equipment.join(", ")}'),
                    trailing: IconButton(
                      icon: Icon(
                        isAdded ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                        color: isAdded ? AppTheme.primaryColor : Colors.grey,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(() {
                          if (isAdded) {
                            _selected.removeWhere((s) => s.exercise.id == ex.id);
                          } else {
                            _selected.add(CustomExerciseConfig(exercise: ex));
                          }
                        });
                      },
                    ),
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
            await AppState.instance.addCustomPlan(
              name,
              _selected
                  .map((e) => {
                        'id': e.exercise.id,
                        'sets': e.sets,
                        'restSeconds': e.restSeconds,
                        'supersetWithNext': e.supersetWithNext,
                      })
                  .toList(),
            );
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
        color: Color(0xFF16181D),
        border: Border(bottom: BorderSide(color: Color(0xFF252A37))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _CalcStat(label: 'Time', value: '~$_estimatedMinutes min', color: const Color(0xFFA78BFA)),
          _CalcStat(label: 'Water', value: '$_recommendedWaterMl ml', color: const Color(0xFFA78BFA)),
          _CalcStat(
            label: overtraining ? 'Volume (High!)' : 'Volume',
            value: '$_totalSets sets',
            color: overtraining ? const Color(0xFF8B5CF6) : AppTheme.primaryColor,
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

