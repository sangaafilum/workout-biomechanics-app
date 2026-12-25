import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/json_exercise_loader.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/data/services/workout_generator_service.dart';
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
  bool _isLoading = true;
  int _selectedDayIndex = DateTime.now().weekday - 1;
  int _weekNumber = 1;
  int _waterConsumedMl = 0;

  Timer? _restTimer;
  int _restRemaining = 0;
  int _restTotal = 45;

  final Map<String, Set<int>> _completedSets = {};

  @override
  void initState() {
    super.initState();
    _weekNumber = AppState.instance.currentWeek;
    JsonExerciseLoader.loadFromAssets().then((list) {
      if (mounted) {
        setState(() {
          _allExercises = list;
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final plan = WorkoutGeneratorService.generateToday(
      goal: state.goal,
      gender: state.gender,
      location: state.location,
      weightKg: state.weightKg,
      isDeload: state.isDeload,
      weekNumber: _weekNumber,
      allExercises: _allExercises,
    );

    final totalSets = plan.exercises.fold<int>(0, (s, p) => s + p.sets);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F14),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan.splitTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(plan.mesocyclePhase, style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor)),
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
                WorkoutCalendarStrip(
                  selectedDayIndex: _selectedDayIndex,
                  weekNumber: _weekNumber,
                  onDaySelected: (i) => setState(() => _selectedDayIndex = i),
                  onPrevWeek: () => setState(() => _weekNumber--),
                  onNextWeek: () => setState(() => _weekNumber++),
                ),
                const SizedBox(height: 14),
                _buildDashboardRow(plan, totalSets),
                const SizedBox(height: 16),
                ...plan.exercises.map((p) => _buildExerciseSetCard(p)),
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

  Widget _buildDashboardRow(DailyWorkoutPlan plan, int totalSets) {
    final waterProgress = (plan.hydrationMl > 0 ? _waterConsumedMl / plan.hydrationMl : 0.0).clamp(0.0, 1.0);

    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            title: 'Time',
            value: '~${plan.estimatedMinutes}m',
            subtitle: 'With 3m swaps',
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
              value: '$_waterConsumedMl/${plan.hydrationMl}',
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
            subtitle: '15 reps • RIR 1-2',
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseSetCard(PlannedExercise planned) {
    final ex = planned.exercise;
    final doneSetIndices = _completedSets.putIfAbsent(ex.id, () => {});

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
                    Text(ex.muscleGroup, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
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
                            Text(ex.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            BiomechanicsDiagram(
                              muscleGroup: ex.muscleGroup,
                              forceVector: ex.forceVector,
                            ),
                            const SizedBox(height: 12),
                            Text('Instructions:', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                            const SizedBox(height: 4),
                            Text(ex.geekNote, style: TextStyle(color: Colors.grey[300], fontSize: 13)),
                            const SizedBox(height: 10),
                            Text('Mistakes to Avoid:', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFAB00))),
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
          ...List.generate(planned.sets, (idx) {
            final isDone = doneSetIndices.contains(idx);
            return CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AppTheme.primaryColor,
              value: isDone,
              title: Text(
                idx == 0 ? 'Set 1 (Warmup) • ${planned.reps} reps' : 'Set ${idx + 1} • ${planned.reps} reps',
                style: TextStyle(
                  fontSize: 13,
                  color: isDone ? AppTheme.primaryColor : Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              onChanged: (val) {
                HapticFeedback.lightImpact();
                setState(() {
                  if (val == true) {
                    doneSetIndices.add(idx);
                    _startRestTimer(planned.restSeconds);
                  } else {
                    doneSetIndices.remove(idx);
                  }
                });
              },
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
          Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }
}
