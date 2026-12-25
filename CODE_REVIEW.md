# BioFit: Code Review

## File Tree
```
lib\main.dart
lib\core\data\datasources\json_exercise_loader.dart
lib\core\data\datasources\json_food_loader.dart
lib\core\data\datasources\local_exercise_datasource.dart
lib\core\data\datasources\local_food_datasource.dart
lib\core\data\services\periodized_workout_engine.dart
lib\core\data\services\smart_food_parser.dart
lib\core\data\services\workout_generator_service.dart
lib\core\presentation\localization\app_locale.dart
lib\core\presentation\navigation\main_shell.dart
lib\core\presentation\theme\app_theme.dart
lib\core\state\app_state.dart
lib\features\home\home_screen.dart
lib\features\knowledge\knowledge_screen.dart
lib\features\nutrition\nutrition_screen.dart
lib\features\onboarding\onboarding_screen.dart
lib\features\progress\progress_screen.dart
lib\features\settings\profile_settings_screen.dart
lib\features\workout\active_workout_sheet.dart
lib\features\workout\animated_exercise_preview.dart
lib\features\workout\biomechanics_diagram.dart
lib\features\workout\custom_program_builder_screen.dart
lib\features\workout\workout_plan_screen.dart
lib\features\workout\workout_screen.dart
lib\features\workout\widgets\rest_timer_banner.dart
lib\features\workout\widgets\workout_calendar_strip.dart
assets\data\biomechanics_rules.json
assets\data\exercises_en.json
assets\data\exercises_gif_compact.json
assets\data\foods_en.csv
assets\data\foods_usda_compact.json
assets\data\muscle_map_male_front.json
assets\data\research_articles.json
assets\data\science_articles.json
assets\data\training_engine_config.json
```

## lib\main.dart
```dart
import 'package:flutter/material.dart';
import 'core/presentation/localization/app_locale.dart';
import 'core/presentation/navigation/main_shell.dart';
import 'core/presentation/theme/app_theme.dart';
import 'core/state/app_state.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.loadFromDisk();
  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocale.current,
      builder: (context, lang, _) {
        return MaterialApp(
          title: 'BioFit: Biomechanics & Nutrition',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: AppState.instance.isOnboarded
              ? const MainShell()
              : const OnboardingScreen(),
        );
      },
    );
  }
}

```

## lib\core\state\app_state.dart
```dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoggedSet {
  final String exerciseName;
  final String muscleGroup;
  final double weightKg;
  final int reps;
  final DateTime timestamp;

  LoggedSet({
    required this.exerciseName,
    required this.muscleGroup,
    required this.weightKg,
    required this.reps,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'exerciseName': exerciseName,
        'muscleGroup': muscleGroup,
        'weightKg': weightKg,
        'reps': reps,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LoggedSet.fromJson(Map<String, dynamic> json) => LoggedSet(
        exerciseName: json['exerciseName'] as String,
        muscleGroup: json['muscleGroup'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
        reps: json['reps'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._();
  AppState._();

  bool _isOnboarded = false;
  String _gender = 'male';
  String _location = 'gym';
  String _goal = 'hypertrophy';
  double _age = 26;
  double _heightCm = 178;
  double _weightKg = 78;
  int _consumedCaloriesToday = 0;
  bool _isDeload = false;
  int _currentWeek = 1;
  List<LoggedSet> _loggedSets = [];
  List<Map<String, dynamic>> _customPlans = [];

  bool get isOnboarded => _isOnboarded;
  String get gender => _gender;
  String get location => _location;
  String get goal => _goal;
  double get age => _age;
  double get heightCm => _heightCm;
  double get weightKg => _weightKg;
  int get consumedCaloriesToday => _consumedCaloriesToday;
  bool get isDeload => _isDeload;
  int get currentWeek => _currentWeek;
  List<LoggedSet> get loggedSets => List.unmodifiable(_loggedSets);
  List<Map<String, dynamic>> get customPlans => List.unmodifiable(_customPlans);

  Future<void> addCustomPlan(String name, List<String> exerciseIds) async {
    _customPlans.add({'name': name, 'exerciseIds': exerciseIds});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'customPlans',
      _customPlans.map((p) => jsonEncode(p)).toList(),
    );
    notifyListeners();
  }

  void setDeload(bool value) {
    if (_isDeload != value) {
      _isDeload = value;
      notifyListeners();
    }
  }

  double get bmr {
    final base = 10 * _weightKg + 6.25 * _heightCm - 5 * _age;
    return _gender == 'male' ? base + 5 : base - 161;
  }

  double get targetCalories {
    final tdee = bmr * 1.55;
    switch (_goal) {
      case 'hypertrophy':
        return tdee + 250;
      case 'fatLoss':
        return tdee - 450;
      default:
        return tdee;
    }
  }

  int get targetProteinG => (_weightKg * 2.0).round();
  int get targetFatG => (_weightKg * 0.9).round();
  int get targetCarbsG {
    final remaining = targetCalories - (targetProteinG * 4 + targetFatG * 9);
    return (remaining / 4).clamp(50, 600).round();
  }

  Future<void> loadFromDisk() async {
    final prefs = await SharedPreferences.getInstance();
    _isOnboarded = prefs.getBool('isOnboarded') ?? false;
    _gender = prefs.getString('gender') ?? 'male';
    _location = prefs.getString('location') ?? 'gym';
    _goal = prefs.getString('goal') ?? 'hypertrophy';
    _age = prefs.getDouble('age') ?? 26;
    _heightCm = prefs.getDouble('heightCm') ?? 178;
    _weightKg = prefs.getDouble('weightKg') ?? 78;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString('lastCalorieDate') ?? todayStr;
    if (savedDate != todayStr) {
      _consumedCaloriesToday = 0;
      await prefs.setInt('consumedCaloriesToday', 0);
      await prefs.setString('lastCalorieDate', todayStr);
    } else {
      _consumedCaloriesToday = prefs.getInt('consumedCaloriesToday') ?? 0;
    }

    final rawSets = prefs.getStringList('loggedSets') ?? [];
    _loggedSets = rawSets
        .map((s) => LoggedSet.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
    final rawPlans = prefs.getStringList('customPlans') ?? [];
    _customPlans = rawPlans
        .map((p) => jsonDecode(p) as Map<String, dynamic>)
        .toList();
    _currentWeek = prefs.getInt('currentWeek') ?? 1;
    notifyListeners();
  }

  Future<void> saveProfile({
    required String gender,
    required String location,
    required String goal,
    required double age,
    required double heightCm,
    required double weightKg,
  }) async {
    _isOnboarded = true;
    _gender = gender;
    _location = location;
    _goal = goal;
    _age = age;
    _heightCm = heightCm;
    _weightKg = weightKg;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isOnboarded', true);
    await prefs.setString('gender', gender);
    await prefs.setString('location', location);
    await prefs.setString('goal', goal);
    await prefs.setDouble('age', age);
    await prefs.setDouble('heightCm', heightCm);
    await prefs.setDouble('weightKg', weightKg);
    notifyListeners();
  }

  Future<void> addLoggedSet(LoggedSet set) async {
    _loggedSets.add(set);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'loggedSets',
      _loggedSets.map((s) => jsonEncode(s.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> addConsumedCalories(int kcal) async {
    _consumedCaloriesToday += kcal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('consumedCaloriesToday', _consumedCaloriesToday);
    await prefs.setString('lastCalorieDate', DateTime.now().toIso8601String().substring(0, 10));
    notifyListeners();
  }

  int get extraBurnMinutesNeeded {
    final excess = _consumedCaloriesToday - targetCalories.round();
    if (excess <= 0) return 0;
    return (excess / 8.0).ceil();
  }

  Map<String, double> get weeklyMuscleLoad {
    final Map<String, int> counts = {};
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    for (final s in _loggedSets) {
      if (s.timestamp.isAfter(weekAgo)) {
        counts[s.muscleGroup] = (counts[s.muscleGroup] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) {
      return {'Chest': 0.0, 'Back': 0.0, 'Legs': 0.0, 'Shoulders': 0.0};
    }
    return counts.map((k, v) => MapEntry(k, (v / 12.0).clamp(0.0, 1.0)));
  }

  String get strengthRank {
    if (_loggedSets.isEmpty) return 'Beginner';
    final maxWeight = _loggedSets.map((e) => e.weightKg).reduce((a, b) => a > b ? a : b);
    final ratio = maxWeight / _weightKg;
    if (ratio >= 1.5) return 'Pro';
    if (ratio >= 1.0) return 'Athlete';
    if (ratio >= 0.6) return 'Intermediate';
    return 'Beginner';
  }

  LoggedSet? getLastSetForExercise(String exerciseName) {
    final matches = _loggedSets.where((s) => s.exerciseName == exerciseName).toList();
    if (matches.isEmpty) return null;
    return matches.last;
  }

  String? getSuggestedNextTarget(String exerciseName) {
    final last = getLastSetForExercise(exerciseName);
    if (last == null) return null;
    if (last.reps >= 12) {
      return '${last.weightKg + 2.5} kg Г— 8вЂ“10';
    }
    return '${last.weightKg} kg Г— ${last.reps + 1}';
  }
}

```

## lib\core\data\services\workout_generator_service.dart
```dart
import '../datasources/local_exercise_datasource.dart';

class PlannedExercise {
  final ExerciseItem exercise;
  final int sets;
  final String reps;
  final int restSeconds;

  const PlannedExercise({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });
}

class DailyWorkoutPlan {
  final String splitTitle;
  final String mesocyclePhase;
  final List<PlannedExercise> exercises;
  final int estimatedMinutes;
  final int hydrationMl;

  const DailyWorkoutPlan({
    required this.splitTitle,
    required this.mesocyclePhase,
    required this.exercises,
    required this.estimatedMinutes,
    required this.hydrationMl,
  });
}

class WorkoutGeneratorService {
  static String _getMesocyclePhase(int weekNumber) {
    final weekInBlock = ((weekNumber - 1) % 8) + 1;
    if (weekInBlock <= 2) return 'Week $weekInBlock/8: Ramp-Up (RIR 2вЂ“3)';
    if (weekInBlock <= 6) return 'Week $weekInBlock/8: Progressive Overload (RIR 1вЂ“2)';
    if (weekInBlock == 7) return 'Week 7/8: Peak Intensity';
    return 'Week 8/8: Deload (-30% volume)';
  }

  static DailyWorkoutPlan generateToday({
    required String goal,
    required String gender,
    required String location,
    required double weightKg,
    required bool isDeload,
    required int weekNumber,
    required List<ExerciseItem> allExercises,
  }) {
    final weekInBlock = ((weekNumber - 1) % 8) + 1;
    final rotationBlock = (weekNumber - 1) ~/ 8;
    final phase = _getMesocyclePhase(weekNumber);

    int baseSets = 5; // 1 warmup + 4 working
    const String reps = '15';
    int restSeconds = gender == 'female' ? 35 : 45;

    if (isDeload || weekInBlock == 8) {
      baseSets = 3;
    }

    final filtered = allExercises.where((e) => e.location == location || e.location == 'both').toList();
    final offset = filtered.isEmpty ? 0 : (rotationBlock * 5) % filtered.length;
    final rotated = filtered.isEmpty
        ? <ExerciseItem>[]
        : [...filtered.skip(offset), ...filtered.take(offset)];
    final selected = rotated.take(5).toList();

    final planned = selected
        .map((ex) => PlannedExercise(
              exercise: ex,
              sets: baseSets,
              reps: reps,
              restSeconds: restSeconds,
            ))
        .toList();

    final totalSets = planned.fold<int>(0, (s, p) => s + p.sets);
    final interExerciseRest = (planned.length - 1).clamp(0, 10) * 180;
    final totalSeconds = (totalSets * 45) + (totalSets * restSeconds) + interExerciseRest + 300;
    final estimatedMinutes = (totalSeconds / 60).ceil();
    final hydrationMl = (weightKg * 11.0).round().clamp(500, 1500);

    return DailyWorkoutPlan(
      splitTitle: 'Periodized Split вЂў ${goal.toUpperCase()}',
      mesocyclePhase: phase,
      exercises: planned,
      estimatedMinutes: estimatedMinutes,
      hydrationMl: hydrationMl,
    );
  }
}

```

## lib\core\data\services\periodized_workout_engine.dart
```dart
import 'dart:math';

class GeneratedExercise {
  final String id;
  final String name;
  final String tier;
  final int sets;
  final String reps;
  final int restSeconds;
  final String rir;

  GeneratedExercise({
    required this.id,
    required this.name,
    required this.tier,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.rir,
  });
}

class GeneratedWorkoutPlan {
  final int globalWeek;
  final int mesocycleBlock;
  final String phaseName;
  final String phaseNote;
  final String dayTitle;
  final List<GeneratedExercise> exercises;
  final int estimatedDurationMinutes;
  final int totalWaterMl;
  final String hydrationSchedule;
  final String progressionAdvice;

  GeneratedWorkoutPlan({
    required this.globalWeek,
    required this.mesocycleBlock,
    required this.phaseName,
    required this.phaseNote,
    required this.dayTitle,
    required this.exercises,
    required this.estimatedDurationMinutes,
    required this.totalWaterMl,
    required this.hydrationSchedule,
    required this.progressionAdvice,
  });
}

class PeriodizedWorkoutEngine {
  final Map<String, dynamic> config;

  PeriodizedWorkoutEngine(this.config);

  GeneratedWorkoutPlan generateDay({
    required int weekNumber,
    required int dayIndex,
    required String gender,
    required String goalKey,
    required double userWeightKg,
  }) {
    final int blockIndex = (weekNumber - 1) ~/ 8;
    final int weekInCycle = ((weekNumber - 1) % 8) + 1;

    final goal = config['goals'][goalKey] as Map<String, dynamic>;
    final phase = (config['mesocycle_phases'] as List)
        .firstWhere((p) => p['week'] == weekInCycle) as Map<String, dynamic>;

    final String templateKey = gender == 'female' ? 'female_4_days' : 'male_4_days';
    final dayTemplate = (config['split_templates'][templateKey] as List)
        .firstWhere((d) => d['day_index'] == dayIndex) as Map<String, dynamic>;

    final List<String> slots = List<String>.from(dayTemplate['slots'] as List);
    final pools = config['exercise_rotation_pools'] as Map<String, dynamic>;

    final int baseRest = gender == 'female'
        ? (goal['rest_sec_female'] as num).toInt()
        : (goal['rest_sec_male'] as num).toInt();
    final double volumeMult = (phase['volume_mult'] as num).toDouble();

    final List<GeneratedExercise> exercises = [];
    int totalSeconds = 300;
    final Map<String, int> slotUsageInDay = {};

    for (final slot in slots) {
      final List pool = pools[slot] as List;
      final int dayOffset = slotUsageInDay[slot] ?? 0;
      slotUsageInDay[slot] = dayOffset + 1;

      final int selectedIndex = (blockIndex + dayOffset) % pool.length;
      final exData = pool[selectedIndex] as Map<String, dynamic>;

      final bool isCompound = exData['tier'] == 'compound';
      final int baseSets = isCompound
          ? (goal['sets_compound'] as num).toInt()
          : (goal['sets_isolation'] as num).toInt();

      final int finalSets = max(2, (baseSets * volumeMult).round());
      final String reps = isCompound
          ? goal['reps_compound'] as String
          : goal['reps_isolation'] as String;

      final int restSec = weekInCycle == 8 ? (baseRest * 0.8).round() : baseRest;

      exercises.add(GeneratedExercise(
        id: exData['id'] as String,
        name: exData['name'] as String,
        tier: exData['tier'] as String,
        sets: finalSets,
        reps: reps,
        restSeconds: restSec,
        rir: phase['rir'] as String,
      ));

      totalSeconds += (finalSets * 45) + ((finalSets - 1) * restSec) + 90;
    }

    final int durationMinutes = (totalSeconds / 60).round();
    final double waterPerKg = (goal['water_ml_per_kg'] as num).toDouble();
    final double durationFactor = durationMinutes / 60.0;
    final int totalWaterMl = ((userWeightKg * waterPerKg * max(0.8, durationFactor)) / 50).round() * 50;
    const int sipIntervalMin = 12;
    final int sipsCount = max(3, durationMinutes ~/ sipIntervalMin);
    final int mlPerSip = (totalWaterMl / sipsCount).round();

    return GeneratedWorkoutPlan(
      globalWeek: weekNumber,
      mesocycleBlock: blockIndex + 1,
      phaseName: phase['name'] as String,
      phaseNote: phase['note'] as String,
      dayTitle: dayTemplate['title'] as String,
      exercises: exercises,
      estimatedDurationMinutes: durationMinutes,
      totalWaterMl: totalWaterMl,
      hydrationSchedule: 'Drink ~$mlPerSip ml every $sipIntervalMin min (between sets)',
      progressionAdvice: goal['progression_rule'] as String,
    );
  }
}

```

## lib\features\workout\workout_plan_screen.dart
```dart
import 'dart:async';
import 'dart:convert';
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
  int _selectedDayIndex = 0;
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

  int _mapDayIndex(int weekdayIdx) {
    if (weekdayIdx == 0) return 1;
    if (weekdayIdx == 2) return 2;
    if (weekdayIdx == 4) return 3;
    return 4;
  }

  ExerciseItem _matchExercise(GeneratedExercise gen) {
    final words = gen.name.toLowerCase().split(RegExp(r'[^a-z]+')).where((w) => w.length > 3).toList();
    for (final ex in _allExercises) {
      final lower = ex.name.toLowerCase();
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
      geekNote: 'Perform ${gen.sets} sets Г— ${gen.reps} reps (RIR ${gen.rir}).',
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

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final plan = _engine?.generateDay(
      weekNumber: _weekNumber,
      dayIndex: _mapDayIndex(_selectedDayIndex),
      gender: state.gender,
      goalKey: _mapGoalKey(state.goal),
      userWeightKg: state.weightKg,
    );

    final totalSets = plan?.exercises.fold<int>(0, (s, p) => s + p.sets) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0F14),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan?.dayTitle ?? 'Workout Plan', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(
              plan != null ? 'Block ${plan.mesocycleBlock} вЂў ${plan.phaseName}' : 'Loading...',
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
          if (_isLoading || plan == null)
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
              subtitle: '${(waterProgress * 100).round()}% вЂў every 12m',
              color: const Color(0xFF29B6F6),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            title: 'Volume',
            value: '$totalSets sets',
            subtitle: '$firstReps reps вЂў ${plan.phaseName}',
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseSetCard(GeneratedExercise gen) {
    final ex = _matchExercise(gen);
    final doneSetIndices = _completedSets.putIfAbsent(gen.id, () => {});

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
                    Text(gen.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      '${gen.tier.toUpperCase()} вЂў ${gen.sets} Г— ${gen.reps} вЂў RIR ${gen.rir}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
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
                            Text(ex.commonMistakes.join(' вЂў '), style: TextStyle(color: Colors.grey[300], fontSize: 13)),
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
            return CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AppTheme.primaryColor,
              value: isDone,
              title: Text(
                idx == 0 ? 'Set 1 (Warmup) вЂў ${gen.reps} reps' : 'Set ${idx + 1} вЂў ${gen.reps} reps',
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
                    _startRestTimer(gen.restSeconds);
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
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }
}

```

## lib\features\workout\custom_program_builder_screen.dart
```dart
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
    switch (tag) {
      case 'Chest':
        return m.contains('chest');
      case 'Back':
        return m.contains('back');
      case 'Legs':
        return m.contains('leg');
      case 'Shoulders':
        return m.contains('shoulder');
      case 'Arms':
        return m.contains('arm');
      case 'Waist':
        return m.contains('waist');
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    const muscleTags = ['All', 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Waist'];
    final matches = widget.allExercises
        .where((e) =>
            _matchesMuscle(e, _selectedMuscleTag) &&
            (_search.isEmpty || e.name.toLowerCase().contains(_search.toLowerCase())))
        .take(25)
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
                if (_selected.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('Selected Exercises (Drag to Reorder)', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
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
                          color: const Color(0xFF161922),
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
                              activeColor: const Color(0xFF29B6F6),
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
                    subtitle: Text('${ex.muscleGroup} вЂў ${ex.equipment.join(", ")}'),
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
            await AppState.instance.addCustomPlan(name, _selected.map((e) => e.exercise.id).toList());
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
            label: overtraining ? 'Volume (High!)' : 'Volume',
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

```

## lib\features\workout\biomechanics_diagram.dart
```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_drawing/path_drawing.dart';
import '../../core/presentation/theme/app_theme.dart';

/// РђРЅР°С‚РѕРјРёС‡РµСЃРєР°СЏ СЃС…РµРјР° С‡РµР»РѕРІРµРєР° РёР· MuscleMap СЃ РїРѕРґСЃРІРµС‚РєРѕР№ СЂР°Р±РѕС‡РёС… РјС‹С€С†
class BiomechanicsDiagram extends StatefulWidget {
  final String muscleGroup;
  final String forceVector;

  const BiomechanicsDiagram({
    super.key,
    required this.muscleGroup,
    required this.forceVector,
  });

  @override
  State<BiomechanicsDiagram> createState() => _BiomechanicsDiagramState();
}

class _BiomechanicsDiagramState extends State<BiomechanicsDiagram> {
  static Map<String, List<Path>>? _cachedPaths;

  @override
  void initState() {
    super.initState();
    _loadPaths();
  }

  Future<void> _loadPaths() async {
    if (_cachedPaths != null) return;
    try {
      final raw = await rootBundle.loadString('assets/data/muscle_map_male_front.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final Map<String, List<Path>> parsed = {};
      for (final entry in decoded.entries) {
        final list = (entry.value as List<dynamic>).cast<String>();
        parsed[entry.key] = list.map((s) => parseSvgPathData(s)).toList();
      }
      _cachedPaths = parsed;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.darkBackground.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _cachedPaths == null
                ? null
                : () {
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: AppTheme.darkSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: SizedBox(
                            width: 280,
                            height: 420,
                            child: CustomPaint(
                              painter: _AnatomicalMusclePainter(
                                musclePaths: _cachedPaths!,
                                targetMuscle: widget.muscleGroup.toLowerCase(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
            child: SizedBox(
              width: 72,
              height: 94,
              child: _cachedPaths == null
                  ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : RepaintBoundary(
                      child: CustomPaint(
                        painter: _AnatomicalMusclePainter(
                          musclePaths: _cachedPaths!,
                          targetMuscle: widget.muscleGroup.toLowerCase(),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Target: ${widget.muscleGroup}',
                  style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Force Vector: ${widget.forceVector}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[300], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnatomicalMusclePainter extends CustomPainter {
  final Map<String, List<Path>> musclePaths;
  final String targetMuscle;

  _AnatomicalMusclePainter({required this.musclePaths, required this.targetMuscle});

  bool _isHighlighted(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('chest')) return s == 'chest';
    if (targetMuscle.contains('lower legs') || targetMuscle.contains('calf') || targetMuscle.contains('calves')) return s == 'calves';
    if (targetMuscle.contains('upper legs') || targetMuscle.contains('quad') || targetMuscle.contains('leg')) return s == 'quadriceps';
    if (targetMuscle.contains('upper arms') || targetMuscle.contains('bicep')) return s == 'biceps';
    if (targetMuscle.contains('lower arms') || targetMuscle.contains('forearm')) return s == 'forearm';
    if (targetMuscle.contains('shoulder') || targetMuscle.contains('delt')) return s == 'deltoids';
    if (targetMuscle.contains('waist') || targetMuscle.contains('ab')) return s == 'abs' || s == 'obliques';
    if (targetMuscle.contains('back')) return s == 'trapezius' || s == 'deltoids' || s == 'obliques';
    if (targetMuscle.contains('neck')) return s == 'trapezius';
    if (targetMuscle.contains('cardio')) return s == 'quadriceps' || s == 'calves' || s == 'abs';
    return s == targetMuscle;
  }

  bool _isSynergist(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('chest')) return s == 'deltoids' || s == 'biceps';
    if (targetMuscle.contains('back')) return s == 'biceps' || s == 'forearm';
    if (targetMuscle.contains('upper legs')) return s == 'calves' || s == 'abs';
    if (targetMuscle.contains('upper arms')) return s == 'forearm' || s == 'deltoids';
    if (targetMuscle.contains('shoulder')) return s == 'trapezius' || s == 'chest';
    if (targetMuscle.contains('waist')) return s == 'quadriceps';
    return false;
  }

  bool _isStabilizer(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('upper arms')) return s == 'abs' || s == 'quadriceps' || s == 'trapezius';
    if (targetMuscle.contains('chest')) return s == 'abs' || s == 'forearm';
    if (targetMuscle.contains('back')) return s == 'abs' || s == 'quadriceps';
    if (targetMuscle.contains('upper legs')) return s == 'obliques' || s == 'trapezius';
    if (targetMuscle.contains('shoulder')) return s == 'abs' || s == 'quadriceps';
    return s == 'abs';
  }

  @override
  void paint(Canvas canvas, Size size) {
    // MuscleMap coordinate space is roughly 0..724 x 0..1448
    final scale = size.height / 1448.0;
    canvas.save();
    canvas.translate((size.width - 724 * scale) / 2, 0);
    canvas.scale(scale, scale);

    final basePaint = Paint()
      ..color = const Color(0xFF262A34)
      ..style = PaintingStyle.fill;

    final baseStrokePaint = Paint()
      ..color = const Color(0xFF3E4554)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final hotGlowPaint = Paint()
      ..color = const Color(0xFFFF3B30).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final hotPaint = Paint()
      ..color = const Color(0xFFFF3B30)
      ..style = PaintingStyle.fill;

    final synergistPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.fill;

    final stabilizerPaint = Paint()
      ..color = const Color(0xFF29B6F6)
      ..style = PaintingStyle.fill;

    for (final entry in musclePaths.entries) {
      final isHot = _isHighlighted(entry.key);
      final isSynergist = !isHot && _isSynergist(entry.key);
      final isStabilizer = !isHot && !isSynergist && _isStabilizer(entry.key);
      final paint = isHot
          ? hotPaint
          : (isSynergist ? synergistPaint : (isStabilizer ? stabilizerPaint : basePaint));
      for (final path in entry.value) {
        if (isHot) canvas.drawPath(path, hotGlowPaint);
        canvas.drawPath(path, paint);
        if (!isHot && !isSynergist && !isStabilizer) {
          canvas.drawPath(path, baseStrokePaint);
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnatomicalMusclePainter oldDelegate) => oldDelegate.targetMuscle != targetMuscle;
}

```

## lib\features\nutrition\nutrition_screen.dart
```dart
import 'package:flutter/material.dart';
import '../../core/data/datasources/json_food_loader.dart';
import '../../core/data/datasources/local_food_datasource.dart';
import '../../core/data/services/smart_food_parser.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final LocalFoodDataSource _foodDataSource = LocalFoodDataSource();
  final TextEditingController _scanController = TextEditingController();
  final Set<String> _selectedFridgeIds = {'chicken_breast', 'buckwheat', 'vegetables_mix'};
  List<FoodItem> _usdaFoods = [];
  String _usdaQuery = '';
  String _selectedFoodTag = 'All';

  bool _fuzzyMatch(String text, String query) {
    final t = text.toLowerCase();
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;
    if (t.contains(q)) return true;
    if (q.length >= 4 && t.contains(q.substring(0, q.length - 1))) return true;
    int qi = 0;
    for (int ti = 0; ti < t.length && qi < q.length; ti++) {
      if (t[ti] == q[qi]) qi++;
    }
    return qi == q.length;
  }

  @override
  void initState() {
    super.initState();
    JsonFoodLoader.loadUsdaFoods().then((list) {
      if (mounted) setState(() => _usdaFoods = list);
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  void _parseAndAddFoods() {
    final found = SmartFoodParser.parseInput(_scanController.text);
    if (found.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching foods found. Try e.g. "chicken, rice, eggs".')),
      );
      return;
    }
    setState(() {
      _selectedFridgeIds.addAll(found);
      _scanController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${found.length} item(s) to your Fridge!')),
    );
  }

  List<({String title, List<({FoodItem food, int grams, int kcal, int protein})> items})> _buildMealVariants(
    List<FoodItem> selected,
  ) {
    if (selected.isEmpty) return [];
    final baseMealKcal = AppState.instance.targetCalories / 3.0;

    List<({FoodItem food, int grams, int kcal, int protein})> calc(double multiplier) {
      final kcalPerItem = (baseMealKcal * multiplier) / selected.length;
      return selected.map((food) {
        final rawGrams = food.caloriesPer100g > 0 ? (kcalPerItem / food.caloriesPer100g) * 100 : 100;
        final grams = rawGrams.clamp(30, 350).round();
        final kcal = ((food.caloriesPer100g * grams) / 100).round();
        final protein = ((food.proteinPer100g * grams) / 100).round();
        return (food: food, grams: grams, kcal: kcal, protein: protein);
      }).toList();
    }

    return [
      (title: 'Variant 1: Optimal (${AppState.instance.goal})', items: calc(1.0)),
      (title: 'Variant 2: Light / Fat Loss (-20%)', items: calc(0.8)),
      (title: 'Variant 3: High Energy (+20%)', items: calc(1.2)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final foods = _foodDataSource.getAll();
    final selectedFoods = foods.where((f) => _selectedFridgeIds.contains(f.id)).toList();
    final variants = _buildMealVariants(selectedFoods);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final burnMins = state.extraBurnMinutesNeeded;

        return Scaffold(
          appBar: AppBar(title: const Text('Nutrition & Smart Fridge')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCalorieSynergyCard(state, burnMins),
              const SizedBox(height: 16),
              _buildScannerInputCard(),
              const SizedBox(height: 16),
              _buildUsdaSearchCard(),
              const SizedBox(height: 16),
              _buildFridgeBuilderCard(foods, variants),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalorieSynergyCard(AppState state, int burnMins) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Consumed Today: ${state.consumedCaloriesToday} / ${state.targetCalories.round()} kcal',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (burnMins > 0) ...[
              const SizedBox(height: 8),
              Text(
                'рџ”Ґ Workout Synergy: +$burnMins min brisk walk/cardio recommended to burn excess calories.',
                style: const TextStyle(color: AppTheme.accentOrange, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScannerInputCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.qr_code_scanner_rounded, color: AppTheme.secondaryColor),
                SizedBox(width: 8),
                Text('Receipt / Barcode / Quick Add', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _scanController,
              decoration: InputDecoration(
                hintText: 'Paste receipt text, barcode, or "chicken, rice"...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle_rounded, color: AppTheme.primaryColor),
                  onPressed: _parseAndAddFoods,
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _parseAndAddFoods(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsdaSearchCard() {
    const foodTags = ['All', 'Fruit', 'Vegetable', 'Poultry', 'Beef', 'Dairy', 'Cereal'];
    final matches = (_usdaQuery.isEmpty && _selectedFoodTag == 'All')
        ? <FoodItem>[]
        : _usdaFoods
            .where((f) {
              final matchesTag = _selectedFoodTag == 'All' ||
                  f.category.toLowerCase().contains(_selectedFoodTag.toLowerCase());
              final matchesQuery = _usdaQuery.isEmpty ||
                  _fuzzyMatch(f.name, _usdaQuery) ||
                  _fuzzyMatch(f.category, _usdaQuery);
              return matchesTag && matchesQuery;
            })
            .take(50)
            .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'USDA Database (${_usdaFoods.length} foods вЂў Goal: ${AppState.instance.goal})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Smart search (e.g. "chiken", "aple", "beef")...',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _usdaQuery = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: foodTags.map((tag) {
                  final selected = _selectedFoodTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedFoodTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            ...matches.map(
              (f) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${f.category} вЂў ${f.caloriesPer100g.round()} kcal / 100g'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryColor),
                  onPressed: () {
                    AppState.instance.addConsumedCalories(f.caloriesPer100g.round());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Logged 100g ${f.name} (${f.caloriesPer100g.round()} kcal)')),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFridgeBuilderCard(
    List<FoodItem> allFoods,
    List<({String title, List<({FoodItem food, int grams, int kcal, int protein})> items})> variants,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.kitchen_rounded, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text('Smart Fridge Builder', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allFoods.map((food) {
                final isSelected = _selectedFridgeIds.contains(food.id);
                return FilterChip(
                  label: Text(food.name),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryColor.withOpacity(0.25),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedFridgeIds.add(food.id);
                      } else {
                        _selectedFridgeIds.remove(food.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ...variants.map((v) {
              final totalKcal = v.items.fold<int>(0, (s, p) => s + p.kcal);
              final totalP = v.items.fold<int>(0, (s, p) => s + p.protein);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${v.title} ($totalKcal kcal вЂў ${totalP}g P)',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            AppState.instance.addConsumedCalories(totalKcal);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logged $totalKcal kcal!')),
                            );
                          },
                          child: const Text('Log Meal'),
                        ),
                      ],
                    ),
                    ...v.items.map((p) => Text('вЂў ${p.food.name}: ${p.grams} g (${p.kcal} kcal)')),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

```

## lib\features\knowledge\knowledge_screen.dart
```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/presentation/theme/app_theme.dart';

class KnowledgeScreen extends StatefulWidget {
  const KnowledgeScreen({super.key});

  @override
  State<KnowledgeScreen> createState() => _KnowledgeScreenState();
}

class _KnowledgeScreenState extends State<KnowledgeScreen> {
  String _searchQuery = '';
  String _selectedResearchTag = 'All';
  String _bioQuery = '';
  String _selectedBioTag = 'All';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Knowledge Base'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryColor,
            labelColor: AppTheme.primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Biomechanics & Bio'),
              Tab(text: 'Research Studies'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCoreScienceTab(),
            _buildResearchTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCoreScienceTab() {
    final articles = [
      (
        tag: 'HYPERTROPHY',
        title: 'Muscle Growth: Mechanical Tension & mTOR',
        summary: 'Muscles grow when high mechanical tension is applied close to failure, signaling fibers to adapt.',
        geek: '1. Mechanical Tension: When a muscle contracts against heavy resistance, mechanosensors on the sarcolemma (integrins and focal adhesion kinase, FAK) convert physical force into chemical signals.\n\n'
            '2. mTORC1 Pathway: This mechanical signal activates the mTORC1 (mechanistic Target of Rapamycin Complex 1) pathway, which directly upregulates ribosomal biogenesis and muscle protein synthesis (MPS) for 24вЂ“48 hours.\n\n'
            '3. Practical Takeaway: Train within 1вЂ“3 reps of failure (RIR 1вЂ“3) on 10вЂ“20 weekly sets per muscle group. Chasing "the burn" with light weights is far less effective than progressive overload.',
      ),
      (
        tag: 'DIGESTION',
        title: 'Protein & Carb Digestion Biochemistry',
        summary: 'How food turns into muscle fuel: amino acids rebuild tissue while glucose refills glycogen.',
        geek: '1. Protein Breakdown: Digestion starts in the stomach where hydrochloric acid denatures proteins and pepsin cleaves them into polypeptides. In the small intestine, trypsin and chymotrypsin break them down into di/tripeptides and free amino acids.\n\n'
            '2. The Leucine Trigger: Leucine (~2.5вЂ“3g per meal, roughly 30вЂ“40g of complete protein) acts as the key that turns on MPS.\n\n'
            '3. Carbohydrates & Insulin: Starches break down into glucose, raising blood insulin. Insulin is strongly anti-catabolic: it inhibits muscle protein breakdown (MPB) and drives glucose into muscle glycogen stores.',
      ),
      (
        tag: 'BIOMECHANICS',
        title: 'Leverage, Moment Arm & Resistance Profile',
        summary: 'Changing bench angle or grip width shifts torque to different muscle fibers.',
        geek: '1. Torque Formula: Torque = Force Г— Moment Arm. Maximum mechanical tension on a muscle occurs when the line of force is perpendicular (90В°) to the lever arm.\n\n'
            '2. Stretch-Mediated Hypertrophy: Training a muscle at long sarcomere lengths (the stretched bottom position of incline curls, RDLs, or overhead triceps extensions) stimulates longitudinal sarcomere addition.\n\n'
            '3. Joint Safety: Keep shoulder abduction at 45вЂ“60В° during pressing to protect the anterior glenohumeral capsule and labrum.',
      ),
      (
        tag: 'FAT LOSS',
        title: 'Lipolysis & Preserving Muscle in a Deficit',
        summary: 'A 300вЂ“500 kcal deficit with 1.8вЂ“2.2 g/kg protein forces the body to burn fat instead of muscle.',
        geek: '1. Lipolysis: A caloric deficit lowers baseline insulin and elevates catecholamines (epinephrine/norepinephrine), activating hormone-sensitive lipase (HSL) to mobilize triglycerides from fat cells.\n\n'
            '2. Beta-Oxidation: Free fatty acids are transported via carnitine into mitochondria to be oxidized for ATP.\n\n'
            '3. Muscle Preservation: Keeping protein at 1.8вЂ“2.2 g/kg and maintaining heavy resistance training signals the body that muscle tissue is essential, preventing lean mass loss.',
      ),
    ];

    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data/science_articles.json'),
      builder: (context, snapshot) {
        final List<({String tag, String title, String summary, String geek})> combined = [...articles];
        if (snapshot.hasData) {
          final decoded = jsonDecode(snapshot.data!) as Map<String, dynamic>;
          final extra = (decoded['resultList']?['result'] as List<dynamic>? ?? []);
          for (final item in extra) {
            final m = item as Map<String, dynamic>;
            final title = m['title'] as String? ?? 'Article';
            final year = m['pubYear'] as String? ?? '';
            final journal = m['journalInfo']?['journal']?['title'] as String? ?? 'Biomechanics & Bio';
            final rawAbs = m['abstractText'] as String? ?? '';
            final cleanAbs = rawAbs.replaceAll(RegExp(r'<[^>]*>'), '').trim();
            if (cleanAbs.isNotEmpty) {
              combined.add((
                tag: 'BIO вЂў $year',
                title: title,
                summary: journal,
                geek: cleanAbs,
              ));
            }
          }
        }

        final filtered = combined.where((item) {
          final matchesTag = _selectedBioTag == 'All' ||
              item.tag.toLowerCase().contains(_selectedBioTag.toLowerCase()) ||
              item.title.toLowerCase().contains(_selectedBioTag.toLowerCase()) ||
              item.geek.toLowerCase().contains(_selectedBioTag.toLowerCase());
          final matchesQuery = _bioQuery.isEmpty ||
              item.title.toLowerCase().contains(_bioQuery.toLowerCase()) ||
              item.geek.toLowerCase().contains(_bioQuery.toLowerCase());
          return matchesTag && matchesQuery;
        }).toList();

        const tags = ['All', 'Hypertrophy', 'Biomechanics', 'Nutrition', 'Fat Loss', 'Metabolism'];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ${combined.length} bio articles...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppTheme.darkCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _bioQuery = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: tags.map((tag) {
                  final selected = _selectedBioTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedBioTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing ${filtered.length} of ${combined.length} articles',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return _ArticleCard(
                    tag: item.tag,
                    title: item.title,
                    summary: item.summary,
                    geek: item.geek,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResearchTab() {
    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data/research_articles.json'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
        }
        final decoded = jsonDecode(snapshot.data!) as Map<String, dynamic>;
        final allResults = (decoded['resultList']?['result'] as List<dynamic>? ?? []);
        final results = allResults.where((item) {
          final m = item as Map<String, dynamic>;
          final t = (m['title'] as String? ?? '').toLowerCase();
          final a = (m['abstractText'] as String? ?? '').toLowerCase();
          final matchesTag = _selectedResearchTag == 'All' ||
              t.contains(_selectedResearchTag.toLowerCase()) ||
              a.contains(_selectedResearchTag.toLowerCase());
          final q = _searchQuery.toLowerCase();
          final matchesQuery = _searchQuery.isEmpty || t.contains(q) || a.contains(q);
          return matchesTag && matchesQuery;
        }).toList();

        const researchTags = ['All', 'Hypertrophy', 'Biomechanics', 'Protein', 'Resistance', 'Fat Loss'];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ${allResults.length} studies (e.g. mTOR, squat, protein)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppTheme.darkCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: researchTags.map((tag) {
                  final selected = _selectedResearchTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedResearchTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing ${results.length} of ${allResults.length} peer-reviewed studies',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: results.length,
                itemBuilder: (context, index) {
            final item = results[index] as Map<String, dynamic>;
            final title = item['title'] as String? ?? 'Untitled Study';
            final year = item['pubYear'] as String? ?? '';
            final journal = item['journalInfo']?['journal']?['title'] as String? ?? 'PubMed / EuropePMC';
            final authors = item['authorString'] as String? ?? '';
            final rawAbstract = item['abstractText'] as String? ?? '';
            final cleanAbstract = rawAbstract.replaceAll(RegExp(r'<[^>]*>'), '').trim();

            return _ArticleCard(
              tag: 'STUDY вЂў $year',
              title: title,
              summary: journal,
              geek: cleanAbstract.isNotEmpty
                  ? '$cleanAbstract\n\nAuthors: $authors'
                  : 'Authors: $authors',
            );
          },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final String tag;
  final String title;
  final String summary;
  final String geek;

  const _ArticleCard({
    required this.tag,
    required this.title,
    required this.summary,
    required this.geek,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tag,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(summary, style: TextStyle(color: Colors.grey[300])),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text(
                'Deep Dive (Biochemistry / Physics)',
                style: TextStyle(fontSize: 13, color: AppTheme.secondaryColor),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(geek, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

```


