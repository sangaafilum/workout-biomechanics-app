import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/json_exercise_loader.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/data/services/periodized_workout_engine.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';
import 'biomechanics_diagram.dart';
import 'custom_program_builder_screen.dart';
import 'widgets/rest_timer_banner.dart';
import 'widgets/workout_calendar_strip.dart';
import 'workout_screen.dart';

class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  List<ExerciseItem> _allExercises = [];
  PeriodizedWorkoutEngine? _engine;
  bool _isLoading = true;
  int _selectedDayIndex = DateTime.now().weekday - 1;
  int _weekNumber = 1;
  int _waterConsumedMl = 0;
  String _selectedPlanMode = 'smart'; // 'smart' | custom plan name

  Timer? _restTimer;
  int _restRemaining = 0;
  int _restTotal = 45;

  final Map<String, Set<int>> _completedSets = {};
  final Map<String, double> _setWeights = {};
  final Map<String, ExerciseItem> _swappedExercises = {};

  @override
  void initState() {
    super.initState();
    _weekNumber = AppState.instance.currentWeek;
    _initData();
  }

  Future<void> _initData() async {
    final exercises = await JsonExerciseLoader.loadFromAssets();
    final rawConfig = await rootBundle.loadString('assets/data/training_engine_config.json');
    final config = jsonDecode(rawConfig) as Map<String, dynamic>;
    if (mounted) {
      setState(() {
        _allExercises = exercises;
        _engine = PeriodizedWorkoutEngine(config);
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }

  String _mapGoalKey(String goal) {
    switch (goal) {
      case 'hypertrophy':
        return 'muscle_gain';
      case 'fatLoss':
        return 'fat_loss';
      case 'recomp':
        return 'recomp_cut';
      default:
        return 'balance';
    }
  }

  int? _mapDayIndex(int weekdayIdx) {
    if (weekdayIdx == 0) return 1;
    if (weekdayIdx == 1) return 2;
    if (weekdayIdx == 3) return 3;
    if (weekdayIdx == 4) return 4;
    return null;
  }

  ExerciseItem _matchExercise(GeneratedExercise gen) {
    final words = gen.name.toLowerCase().split(RegExp(r'[^a-z]+')).where((w) => w.length > 3).toList();
    for (final ex in _allExercises) {
      final lower = ex.name.toLowerCase();
      if (lower.contains('stretch')) continue;
      if (words.any((w) => lower.contains(w))) return ex;
    }
    return ExerciseItem(
      id: gen.id,
      name: gen.name,
      muscleGroup: gen.tier == 'compound' ? 'chest' : 'upper arms',
      synergists: const [],
      location: 'both',
      equipment: const ['gym'],
      forceVector: 'Targeted ${gen.tier} movement',
      commonMistakes: const ['Control the eccentric phase and avoid momentum'],
      alternativeIds: const [],
      geekNote: 'Perform ${gen.sets} sets × ${gen.reps} reps (RIR ${gen.rir}).',
    );
  }

  void _startRestTimer(int seconds) {
    _restTimer?.cancel();
    setState(() {
      _restTotal = seconds;
      _restRemaining = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_restRemaining <= 1) {
        t.cancel();
        HapticFeedback.mediumImpact();
        if (mounted) setState(() => _restRemaining = 0);
      } else if (mounted) {
        setState(() => _restRemaining--);
      }
    });
  }

  double _getSetWeight(String key, String exerciseName, double suggestedWeight, bool isWarmup) {
    return _setWeights.putIfAbsent(key, () {
      final last = AppState.instance.getLastSetForExercise(exerciseName);
      final base = last != null ? last.weightKg : suggestedWeight;
      return isWarmup ? ((base * 0.5 / 2.5).round() * 2.5).clamp(5.0, 200.0) : base;
    });
  }

  void _showWeightPicker(String key, double currentWeight) {
    int selectedIdx = (currentWeight * 2).round().clamp(0, 600);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161922),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => SizedBox(
          height: 280,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        setModal(() => selectedIdx = (selectedIdx - 5).clamp(0, 600));
                        setState(() => _setWeights[key] = selectedIdx * 0.5);
                      },
                      child: const Text('-2.5 kg', style: TextStyle(color: Color(0xFF29B6F6))),
                    ),
                    Text(
                      '${(selectedIdx * 0.5).toStringAsFixed(1)} kg',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                    ),
                    TextButton(
                      onPressed: () {
                        setModal(() => selectedIdx = (selectedIdx + 5).clamp(0, 600));
                        setState(() => _setWeights[key] = selectedIdx * 0.5);
                      },
                      child: const Text('+2.5 kg', style: TextStyle(color: Color(0xFF29B6F6))),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(initialItem: selectedIdx),
                  itemExtent: 36,
                  onSelectedItemChanged: (idx) {
                    HapticFeedback.selectionClick();
                    setState(() => _setWeights[key] = idx * 0.5);
                  },
                  children: List.generate(
                    601,
                    (i) => Center(
                      child: Text(
                        '${(i * 0.5).toStringAsFixed(1)} kg',
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final dayIdx = _mapDayIndex(_selectedDayIndex);
    final plan = (dayIdx != null && _engine != null)
        ? _engine!.generateDay(
            weekNumber: _weekNumber,
            dayIndex: dayIdx,
            gender: state.gender,
            goalKey: _mapGoalKey(state.goal),
            userWeightKg: state.weightKg,
            location: state.location,
            baseMaxWeights: state.baseMaxWeights,
          )
        : null;

    final totalSets = plan?.exercises.fold<int>(0, (s, p) => s + p.sets) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F14),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan?.dayTitle ?? 'Active Recovery Day', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(
              plan != null ? 'Block ${plan.mesocycleBlock} • ${plan.phaseName}' : 'Rest & Hydration',
              style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Exercise Library (1324)',
            icon: const Icon(Icons.menu_book_rounded, color: Color(0xFF29B6F6)),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WorkoutScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Custom Program Builder',
            icon: const Icon(Icons.tune_rounded, color: AppTheme.primaryColor),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CustomProgramBuilderScreen(allExercises: _allExercises),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          else
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _buildPlanSelector(state),
                const SizedBox(height: 10),
                WorkoutCalendarStrip(
                  selectedDayIndex: _selectedDayIndex,
                  weekNumber: _weekNumber,
                  onDaySelected: (i) => setState(() => _selectedDayIndex = i),
                  onPrevWeek: () => setState(() => _weekNumber--),
                  onNextWeek: () => setState(() => _weekNumber++),
                ),
                const SizedBox(height: 14),
                if (_selectedPlanMode != 'smart')
                  ..._buildCustomPlanExercises(state)
                else if (plan == null)
                  _buildRestDayCard(state)
                else ...[
                  _buildDashboardRow(plan, totalSets),
                  const SizedBox(height: 16),
                  ...plan.exercises.map((p) => _buildExerciseSetCard(p)),
                ],
              ],
            ),
          if (_restRemaining > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: RestTimerBanner(
                remainingSeconds: _restRemaining,
                totalSeconds: _restTotal,
                onAdd15: () => setState(() => _restRemaining += 15),
                onSub15: () => setState(() => _restRemaining = (_restRemaining - 15).clamp(0, 600)),
                onSkip: () {
                  _restTimer?.cancel();
                  setState(() => _restRemaining = 0);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlanSelector(AppState state) {
    final modes = ['smart', ...state.customPlans.map((p) => p['name'] as String)];
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: modes.map((m) {
          final isSelected = _selectedPlanMode == m;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                m == 'smart' ? 'Smart Plan (104w)' : m,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.black : Colors.white,
                ),
              ),
              selected: isSelected,
              backgroundColor: const Color(0xFF161922),
              selectedColor: AppTheme.primaryColor,
              onSelected: (_) => setState(() => _selectedPlanMode = m),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<Widget> _buildCustomPlanExercises(AppState state) {
    final planData = state.customPlans.firstWhere((p) => p['name'] == _selectedPlanMode);
    final items = (planData['exercises'] as List<dynamic>? ?? []);
    return items.map((raw) {
      final map = raw as Map<String, dynamic>;
      final id = map['id'] as String;
      final sets = (map['sets'] as num? ?? 4).toInt();
      final rest = (map['restSeconds'] as num? ?? 60).toInt();
      final ex = _allExercises.where((e) => e.id == id).firstOrNull;
      if (ex == null) return const SizedBox.shrink();
      return _buildExerciseSetCard(GeneratedExercise(
        id: ex.id,
        name: ex.name,
        tier: 'custom',
        sets: sets,
        reps: '10-12',
        restSeconds: rest,
        rir: '1-2',
        suggestedWeightKg: 20.0,
      ));
    }).toList();
  }

  Widget _buildRestDayCard(AppState state) {
    final dailyWater = (state.weightKg * 35).round();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF29B6F6).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Recovery & Rest Day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF29B6F6))),
          const SizedBox(height: 10),
          Text('• Daily Water Target: $dailyWater ml', style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          const Text('• Activity: 8,000–10,000 steps + 10 min light stretching', style: TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          const Text('• Focus: Sleep 7–9h and hit your daily protein target.', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDashboardRow(GeneratedWorkoutPlan plan, int totalSets) {
    final waterProgress = (plan.totalWaterMl > 0 ? _waterConsumedMl / plan.totalWaterMl : 0.0).clamp(0.0, 1.0);
    final firstReps = plan.exercises.isNotEmpty ? plan.exercises.first.reps : '8-12';

    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            title: 'Time',
            value: '~${plan.estimatedDurationMinutes}m',
            subtitle: 'Week ${plan.globalWeek}/104',
            color: const Color(0xFF29B6F6),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _waterConsumedMl += 150);
            },
            child: _MetricCard(
              title: 'Water (+150ml)',
              value: '$_waterConsumedMl/${plan.totalWaterMl}',
              subtitle: '${(waterProgress * 100).round()}% • every 12m',
              color: const Color(0xFF29B6F6),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            title: 'Volume',
            value: '$totalSets sets',
            subtitle: '$firstReps reps • ${plan.phaseName}',
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseSetCard(GeneratedExercise gen) {
    final ex = _swappedExercises[gen.id] ?? _matchExercise(gen);
    final doneSetIndices = _completedSets.putIfAbsent(gen.id, () => {});
    final nextTarget = AppState.instance.getSuggestedNextTarget(ex.name);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (ex.imageUrls.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.network(ex.imageUrls.first, fit: BoxFit.contain),
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(ex.imageUrls.first, width: 56, height: 56, fit: BoxFit.cover),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      '${gen.tier.toUpperCase()} • ${gen.sets} × ${gen.reps} • RIR ${gen.rir}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    if (nextTarget != null)
                      Text('Target: $nextTarget', style: const TextStyle(color: AppTheme.primaryColor, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Machine Busy / Swap',
                icon: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF29B6F6)),
                onPressed: () {
                  final alts = _allExercises
                      .where((e) => e.muscleGroup == ex.muscleGroup && e.id != ex.id)
                      .take(5)
                      .toList();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: const Color(0xFF161922),
                    builder: (ctx) => ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text('Swap: ${ex.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        ...alts.map((alt) => ListTile(
                              title: Text(alt.name),
                              subtitle: Text(alt.equipment.join(', ')),
                              trailing: const Icon(Icons.check_circle_outline, color: AppTheme.primaryColor),
                              onTap: () {
                                setState(() => _swappedExercises[gen.id] = alt);
                                Navigator.pop(ctx);
                              },
                            )),
                      ],
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.accessibility_new_rounded, color: AppTheme.primaryColor),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: const Color(0xFF161922),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(gen.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            BiomechanicsDiagram(
                              muscleGroup: ex.muscleGroup,
                              forceVector: ex.forceVector,
                            ),
                            const SizedBox(height: 12),
                            const Text('Instructions:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                            const SizedBox(height: 4),
                            Text(ex.geekNote, style: TextStyle(color: Colors.grey[300], fontSize: 13)),
                            const SizedBox(height: 10),
                            const Text('Mistakes to Avoid:', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFAB00))),
                            const SizedBox(height: 4),
                            Text(ex.commonMistakes.join(' • '), style: TextStyle(color: Colors.grey[300], fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(gen.sets, (idx) {
            final isDone = doneSetIndices.contains(idx);
            final key = '${gen.id}_$idx';
            final weight = _getSetWeight(key, gen.name, gen.suggestedWeightKg, idx == 0);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      idx == 0 ? 'Set 1 (Warmup) • ${gen.reps}' : 'Set ${idx + 1} • ${gen.reps}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDone ? AppTheme.primaryColor : Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showWeightPicker(key, weight),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0F14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF252A37)),
                      ),
                      child: Text(
                        '${weight.toStringAsFixed(1)} kg',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  Checkbox(
                    activeColor: AppTheme.primaryColor,
                    value: isDone,
                    onChanged: (val) {
                      HapticFeedback.lightImpact();
                      setState(() {
                        if (val == true) {
                          doneSetIndices.add(idx);
                          AppState.instance.addLoggedSet(LoggedSet(
                            exerciseName: gen.name,
                            muscleGroup: ex.muscleGroup,
                            weightKg: weight,
                            reps: 10,
                            timestamp: DateTime.now(),
                          ));
                          _startRestTimer(gen.restSeconds);
                        } else {
                          doneSetIndices.remove(idx);
                        }
                      });
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }
}
