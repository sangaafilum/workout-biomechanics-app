# BioFit: Code Review

## File Tree
```
lib\main.dart
lib\core\data\datasources\json_exercise_loader.dart
lib\core\data\datasources\json_food_loader.dart
lib\core\data\datasources\local_exercise_datasource.dart
lib\core\data\datasources\local_food_datasource.dart
lib\core\data\services\health_sync_service.dart
lib\core\data\services\notification_service.dart
lib\core\data\services\periodized_workout_engine.dart
lib\core\data\services\smart_food_parser.dart
lib\core\data\services\workout_generator_service.dart
lib\core\presentation\localization\app_locale.dart
lib\core\presentation\navigation\main_shell.dart
lib\core\presentation\theme\app_theme.dart
lib\core\presentation\widgets\premium_card.dart
lib\core\presentation\widgets\pro_gate.dart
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
  int _consumedProteinToday = 0;
  int _consumedFatToday = 0;
  int _consumedCarbsToday = 0;
  int _rolloverExcessKcal = 0;
  bool _isDeload = false;
  bool _isPro = true;
  String _experienceLevel = 'Intermediate'; // 'Beginner' | 'Intermediate' | 'Pro'
  String _readinessState = 'In Rhythm'; // 'In Rhythm' | 'Break 1-2w' | 'Break >2w' | '2nd Day'
  int _currentWeek = 1;
  List<LoggedSet> _loggedSets = [];
  List<Map<String, dynamic>> _customPlans = [];
  final Map<String, double> _baseMaxWeights = {};

  Map<String, double> get baseMaxWeights {
    if (_baseMaxWeights.isNotEmpty) return Map.unmodifiable(_baseMaxWeights);
    final mult = _gender == 'female' ? 0.65 : 1.0;
    return {
      'bench_press': ((_weightKg * 0.85 * mult) / 2.5).round() * 2.5,
      'squat': ((_weightKg * 1.15 * mult) / 2.5).round() * 2.5,
      'deadlift': ((_weightKg * 1.35 * mult) / 2.5).round() * 2.5,
      'overhead_press': ((_weightKg * 0.55 * mult) / 2.5).round() * 2.5,
      'row': ((_weightKg * 0.80 * mult) / 2.5).round() * 2.5,
    };
  }

  bool get isOnboarded => _isOnboarded;
  String get gender => _gender;
  String get location => _location;
  String get goal => _goal;
  double get age => _age;
  double get heightCm => _heightCm;
  double get weightKg => _weightKg;
  int get consumedCaloriesToday => _consumedCaloriesToday;
  int get consumedProteinToday => _consumedProteinToday;
  int get consumedFatToday => _consumedFatToday;
  int get consumedCarbsToday => _consumedCarbsToday;
  int get rolloverExcessKcal => _rolloverExcessKcal;

  Future<void> activateAntiCrash(int excess) async {
    _rolloverExcessKcal = excess;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('rolloverExcessKcal', excess);
    notifyListeners();
  }
  int get dailyWaterTargetMl => (_weightKg * 35).round();
  bool? _overrideTrainingDay;
  bool get isTrainingDayToday {
    if (_overrideTrainingDay != null) return _overrideTrainingDay!;
    final wd = DateTime.now().weekday;
    return wd == 1 || wd == 2 || wd == 4 || wd == 5;
  }

  void toggleTrainingDay() {
    _overrideTrainingDay = !isTrainingDayToday;
    notifyListeners();
  }

  Future<void> resetDailyMacros() async {
    _consumedCaloriesToday = 0;
    _consumedProteinToday = 0;
    _consumedFatToday = 0;
    _consumedCarbsToday = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('consumedCaloriesToday', 0);
    await prefs.setInt('consumedProteinToday', 0);
    await prefs.setInt('consumedFatToday', 0);
    await prefs.setInt('consumedCarbsToday', 0);
    notifyListeners();
  }
  bool get isDeload => _isDeload;
  bool get isPro => _isPro;
  String get experienceLevel => _experienceLevel;
  String get readinessState => _readinessState;

  void setExperienceAndReadiness({String? experience, String? readiness}) {
    if (experience != null) _experienceLevel = experience;
    if (readiness != null) _readinessState = readiness;
    notifyListeners();
  }

  Future<void> setPro(bool value) async {
    _isPro = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPro', value);
    notifyListeners();
  }
  int get currentWeek => _currentWeek;
  List<LoggedSet> get loggedSets => List.unmodifiable(_loggedSets);
  List<Map<String, dynamic>> get customPlans => List.unmodifiable(_customPlans);

  Future<void> addCustomPlan(String name, List<Map<String, dynamic>> exercises) async {
    _customPlans.add({'name': name, 'exercises': exercises});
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
    final train = isTrainingDayToday;
    final antiCrashDeduction = (_rolloverExcessKcal / 3.0).round();
    double base;
    switch (_goal) {
      case 'hypertrophy':
        base = train ? tdee + 350 : tdee + 150;
        break;
      case 'fatLoss':
        base = train ? tdee - 400 : tdee - 550;
        break;
      case 'recomp':
        base = train ? tdee - 200 : tdee - 350;
        break;
      default:
        base = tdee;
    }
    return (base - antiCrashDeduction).clamp(1200, 6000);
  }

  int get targetProteinG {
    switch (_goal) {
      case 'hypertrophy':
        return (_weightKg * 2.0).round();
      case 'fatLoss':
        return (_weightKg * 2.1).round();
      case 'recomp':
        return (_weightKg * 2.3).round();
      default:
        return (_weightKg * 1.8).round();
    }
  }

  int get targetFatG {
    switch (_goal) {
      case 'fatLoss':
        return (_weightKg * 0.8).round();
      case 'recomp':
        return (_weightKg * 0.85).round();
      default:
        return (_weightKg * 0.9).round();
    }
  }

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
      _consumedProteinToday = 0;
      _consumedFatToday = 0;
      _consumedCarbsToday = 0;
      await prefs.setInt('consumedCaloriesToday', 0);
      await prefs.setInt('consumedProteinToday', 0);
      await prefs.setInt('consumedFatToday', 0);
      await prefs.setInt('consumedCarbsToday', 0);
      await prefs.setString('lastCalorieDate', todayStr);
    } else {
      _consumedCaloriesToday = prefs.getInt('consumedCaloriesToday') ?? 0;
      _consumedProteinToday = prefs.getInt('consumedProteinToday') ?? 0;
      _consumedFatToday = prefs.getInt('consumedFatToday') ?? 0;
      _consumedCarbsToday = prefs.getInt('consumedCarbsToday') ?? 0;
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

  Future<void> addConsumedMacros({
    required int kcal,
    required int protein,
    required int fat,
    required int carbs,
  }) async {
    _consumedCaloriesToday += kcal;
    _consumedProteinToday += protein;
    _consumedFatToday += fat;
    _consumedCarbsToday += carbs;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('consumedCaloriesToday', _consumedCaloriesToday);
    await prefs.setInt('consumedProteinToday', _consumedProteinToday);
    await prefs.setInt('consumedFatToday', _consumedFatToday);
    await prefs.setInt('consumedCarbsToday', _consumedCarbsToday);
    await prefs.setString('lastCalorieDate', DateTime.now().toIso8601String().substring(0, 10));
    notifyListeners();
  }

  Future<void> addConsumedCalories(int kcal) => addConsumedMacros(kcal: kcal, protein: 0, fat: 0, carbs: 0);

  int get extraBurnMinutesNeeded {
    final excess = _consumedCaloriesToday - targetCalories.round();
    if (excess <= 0) return 0;
    return (excess / 8.0).ceil();
  }

  Map<String, double> get weeklyMuscleLoad {
    final Map<String, int> counts = {
      'Chest': 0,
      'Back': 0,
      'Quads': 0,
      'Hamstrings & Glutes': 0,
      'Shoulders': 0,
      'Biceps': 0,
      'Triceps': 0,
      'Abs & Core': 0,
    };
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    for (final s in _loggedSets) {
      if (s.timestamp.isAfter(weekAgo)) {
        final m = s.muscleGroup.toLowerCase();
        final n = s.exerciseName.toLowerCase();
        if (m.contains('chest') || n.contains('bench')) {
          counts['Chest'] = counts['Chest']! + 1;
        } else if (m.contains('back') || n.contains('row') || n.contains('pulldown')) {
          counts['Back'] = counts['Back']! + 1;
        } else if (n.contains('glute') || n.contains('hip') || n.contains('rdl') || n.contains('curl')) {
          counts['Hamstrings & Glutes'] = counts['Hamstrings & Glutes']! + 1;
        } else if (m.contains('leg') || n.contains('squat')) {
          counts['Quads'] = counts['Quads']! + 1;
        } else if (m.contains('shoulder') || n.contains('raise') || n.contains('press')) {
          counts['Shoulders'] = counts['Shoulders']! + 1;
        } else if (n.contains('tricep') || n.contains('pushdown')) {
          counts['Triceps'] = counts['Triceps']! + 1;
        } else if (m.contains('arm') || n.contains('bicep')) {
          counts['Biceps'] = counts['Biceps']! + 1;
        } else {
          counts['Abs & Core'] = counts['Abs & Core']! + 1;
        }
      }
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
      return '${last.weightKg + 2.5} kg x 8-10';
    }
    return '${last.weightKg} kg x ${last.reps + 1}';
  }
}

```

## lib\core\presentation\theme\app_theme.dart
```dart
import 'package:flutter/material.dart';

class AppTypography {
  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.0,
    color: Color(0xFFA1A1AA),
  );

  static const TextStyle metricLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    fontFeatures: [FontFeature.tabularFigures()],
    color: Color(0xFFFFFFFF),
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: Color(0xFFE4E4E7),
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Color(0xFFA1A1AA),
  );
}

class AppTheme {
  static const Color primaryColor = Color(0xFFFFFFFF); // Nike Pure White
  static const Color secondaryColor = Color(0xFFA78BFA); // Soft Lavender
  static const Color accentOrange = Color(0xFFFF5A36); // Strava Coral-Orange
  static const Color iceBlue = Color(0xFF7DD3FC);
  static const Color darkBackground = Color(0xFF0B0C0E);
  static const Color darkSurface = Color(0xFF16181D);
  static const Color darkCard = Color(0xFF16181D);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: darkSurface,
        error: accentOrange,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF262932), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF20232B),
        selectedColor: primaryColor,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF20232B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.screenTitle,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0E1014),
        selectedItemColor: accentOrange,
        unselectedItemColor: Color(0xFF71717A),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

```

## lib\core\presentation\widgets\premium_card.dart
```dart
import 'package:flutter/material.dart';

class PremiumGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const PremiumGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF262932), width: 1),
      ),
      child: child,
    );
  }
}

class PremiumGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  const PremiumGradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFFFFF),
          foregroundColor: const Color(0xFF0B0C0E),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFF0B0C0E), size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(color: Color(0xFF0B0C0E), fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

```

## lib\core\presentation\widgets\pro_gate.dart
```dart
import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../theme/app_theme.dart';

class ProFeatureBadge extends StatelessWidget {
  const ProFeatureBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF8B5CF6)]),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );
  }
}

class ProGate extends StatelessWidget {
  final Widget child;
  final String featureName;

  const ProGate({super.key, required this.child, required this.featureName});

  static void showUpgradeDialog(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16181D),
        title: const Row(
          children: [
            ProFeatureBadge(),
            SizedBox(width: 8),
            Text('BioFit Pro'),
          ],
        ),
        content: Text(
          '$featureName is part of BioFit Pro.\n\nUnlock 104-week periodization, 7-day shopping lists, barcode/OCR scanner, smartwatch sync, and unlimited custom programs.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
            onPressed: () {
              AppState.instance.setPro(true);
              Navigator.pop(ctx);
            },
            child: const Text('Enable Pro (Test)'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AppState.instance.isPro) return child;
    return GestureDetector(
      onTap: () => showUpgradeDialog(context, featureName),
      child: AbsorbPointer(child: child),
    );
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
    if (weekInBlock <= 2) return 'Week $weekInBlock/8: Ramp-Up (RIR 2-3)';
    if (weekInBlock <= 6) return 'Week $weekInBlock/8: Progressive Overload (RIR 1-2)';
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
      splitTitle: 'Periodized Split  |  ${goal.toUpperCase()}',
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
  final double suggestedWeightKg;

  GeneratedExercise({
    required this.id,
    required this.name,
    required this.tier,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.rir,
    required this.suggestedWeightKg,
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
    String location = 'gym',
    Map<String, double>? baseMaxWeights,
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
      final double baseW = _estimateBaseWeight(exData['id'] as String, isCompound, userWeightKg, baseMaxWeights);
      final double phaseMult = weekInCycle == 8
          ? 0.70
          : (weekInCycle <= 2 ? 0.80 : (weekInCycle <= 4 ? 0.92 : (weekInCycle == 6 ? 1.07 : 1.0)));
      final double blockMult = 1.0 + (blockIndex * 0.015);
      final double step = isCompound ? 2.5 : 1.0;
      final double suggestedW = ((baseW * phaseMult * blockMult) / step).round() * step;

      final String exName = location == 'home'
          ? '${exData['name']} (Home / Dumbbell)'
          : exData['name'] as String;

      exercises.add(GeneratedExercise(
        id: exData['id'] as String,
        name: exName,
        tier: exData['tier'] as String,
        sets: finalSets,
        reps: reps,
        restSeconds: restSec,
        rir: phase['rir'] as String,
        suggestedWeightKg: suggestedW.clamp(5.0, 300.0),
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

  double _estimateBaseWeight(String id, bool isCompound, double weightKg, Map<String, double>? maxes) {
    final m = maxes ?? {};
    if (id.contains('bench') || id.contains('chest')) return m['bench_press'] ?? weightKg * 0.75;
    if (id.contains('squat') || id.contains('leg_press')) return m['squat'] ?? weightKg * 1.0;
    if (id.contains('deadlift') || id.contains('rdl') || id.contains('hip_thrust')) return m['deadlift'] ?? weightKg * 1.1;
    if (id.contains('press') || id.contains('arnold')) return m['overhead_press'] ?? weightKg * 0.45;
    if (id.contains('row') || id.contains('pulldown')) return m['row'] ?? weightKg * 0.70;
    return isCompound ? weightKg * 0.6 : weightKg * 0.25;
  }
}

```

## lib\core\data\services\health_sync_service.dart
```dart
import 'package:flutter/foundation.dart';

class HealthSnapshot {
  final int stepsToday;
  final int activeCaloriesToday;
  final double sleepHoursLastNight;

  const HealthSnapshot({
    required this.stepsToday,
    required this.activeCaloriesToday,
    required this.sleepHoursLastNight,
  });
}

///       Google Health Connect (Android)   Apple HealthKit (iOS)
class HealthSyncService {
  static Future<HealthSnapshot> fetchToday() async {
    if (kIsWeb) {
      //   Web              
      return const HealthSnapshot(
        stepsToday: 0,
        activeCaloriesToday: 0,
        sleepHoursLastNight: 7.5,
      );
    }
    //   Android/iOS       `health`      
    return const HealthSnapshot(
      stepsToday: 0,
      activeCaloriesToday: 0,
      sleepHoursLastNight: 7.5,
    );
  }
}

```

## lib\core\data\services\notification_service.dart
```dart
import 'package:flutter/material.dart';

///       (Pre-workout,  ,    )
class NotificationService {
  static void showPreWorkoutCarbReminder(BuildContext context) {
    _showBanner(context, '  1.5h to workout: Time to close your pre-workout carb window!');
  }

  static void showHydrationReminder(BuildContext context) {
    _showBanner(context, '  Hydration check: Take 2-3 sips of water (~100 ml).');
  }

  static void showEveningProteinReminder(BuildContext context, int remainingProteinG) {
    if (remainingProteinG > 30) {
      _showBanner(context, '  $remainingProteinG g protein left today   don\'t forget your evening protein!');
    }
  }

  static void _showBanner(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A1F2E),
      ),
    );
  }
}

```

## lib\features\home\home_screen.dart
```dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';
import '../settings/profile_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _sleepQuality = 4;
  double _muscleSoreness = 2;
  double _stressLevel = 2;

  bool get _needsDeload => _sleepQuality <= 2 || _muscleSoreness >= 4 || _stressLevel >= 4;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return Scaffold(
          appBar: AppBar(
            title: const Text('BioFit   Today'),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildProfileBanner(context, state),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Switch to Workouts tab to start your 5-set session!')),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text("Start Today's Workout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 16),
              _buildDailyMacrosCard(context, state),
              const SizedBox(height: 16),
              _buildRecoveryCheckIn(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileBanner(BuildContext context, AppState state) {
    final locLabel = state.location == 'gym' ? 'Gym' : 'Home';
    final goalLabel = state.goal == 'hypertrophy'
        ? 'Muscle'
        : (state.goal == 'fatLoss' ? 'Fat Loss' : 'Balance');

    return GestureDetector(
      onTap: () => _showQuickSwitchSheet(context, state),
      child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.22),
            AppTheme.secondaryColor.withOpacity(0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: AppTheme.primaryColor,
            child: Icon(Icons.bolt_rounded, color: Colors.black, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mode: $locLabel   $goalLabel',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.weightKg.round()} kg   ${state.heightCm.round()} cm   BMR ${state.bmr.round()} (Rest)',
                  style: TextStyle(color: Colors.grey[300], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  void _showQuickSwitchSheet(BuildContext context, AppState state) {
    String loc = state.location;
    String goal = state.goal;
    double weight = state.weightKg;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16181D),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Switch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'gym', label: Text('Gym')),
                  ButtonSegment(value: 'home', label: Text('Home')),
                ],
                selected: {loc},
                onSelectionChanged: (v) => setModal(() => loc = v.first),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'hypertrophy', label: Text('Muscle')),
                  ButtonSegment(value: 'fatLoss', label: Text('Fat Loss')),
                  ButtonSegment(value: 'balance', label: Text('Balance')),
                ],
                selected: {goal},
                onSelectionChanged: (v) => setModal(() => goal = v.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Weight: '),
                  Expanded(
                    child: Slider(
                      value: weight,
                      min: 40,
                      max: 150,
                      divisions: 110,
                      onChanged: (v) => setModal(() => weight = v),
                    ),
                  ),
                  Text('${weight.round()} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
                  onPressed: () async {
                    await state.saveProfile(
                      gender: state.gender,
                      location: loc,
                      goal: goal,
                      age: state.age,
                      heightCm: state.heightCm,
                      weightKg: weight,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyMacrosCard(BuildContext context, AppState state) {
    final calProg = state.targetCalories > 0
        ? (state.consumedCaloriesToday / state.targetCalories).clamp(0.0, 1.0)
        : 0.0;
    final protProg = state.targetProteinG > 0
        ? (state.consumedProteinToday / state.targetProteinG).clamp(0.0, 1.0)
        : 0.0;
    final readinessScore = (((_sleepQuality * 20) + ((6 - _muscleSoreness) * 15) + ((6 - _stressLevel) * 15)) / 2.5)
        .round()
        .clamp(35, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF14161D),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF222530)),
          ),
          child: Text(
            'BIO-READINESS SCORE   $readinessScore%   ${_needsDeload ? "DELOAD" : "OPTIMAL"}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: _needsDeload ? const Color(0xFFFF4D6D) : const Color(0xFFA78BFA),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _TelemetryCard(
                label: 'CALORIES',
                value: '${state.consumedCaloriesToday} / ${state.targetCalories.round()}',
                progress: calProg,
                color: const Color(0xFFFF4D6D),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TelemetryCard(
                label: 'PROTEIN',
                value: '${state.consumedProteinToday} / ${state.targetProteinG}g',
                progress: protProg,
                color: const Color(0xFFA78BFA),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TelemetryCard(
                label: 'HYDRATION',
                value: '1500 / ${state.dailyWaterTargetMl}',
                progress: 0.65,
                color: const Color(0xFF00E5C3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecoveryCheckIn(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.favorite_rounded, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text('Recovery Check-In', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Rate your state before training. Poor sleep or high soreness auto-reduces workout volume by 20% (Deload).',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
            const SizedBox(height: 12),
            _buildSlider('Sleep Quality', _sleepQuality, (v) {
              setState(() => _sleepQuality = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            _buildSlider('Soreness', _muscleSoreness, (v) {
              setState(() => _muscleSoreness = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            _buildSlider('Stress Level', _stressLevel, (v) {
              setState(() => _stressLevel = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _needsDeload
                    ? AppTheme.accentOrange.withOpacity(0.15)
                    : AppTheme.primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _needsDeload
                    ? '  Low recovery detected. Workout volume reduced by 20% (Deload).'
                    : '  Recovery is optimal. Train with full progression.',
                style: TextStyle(
                  color: _needsDeload ? AppTheme.accentOrange : AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            label: value.round().toString(),
            onChanged: onChanged,
          ),
        ),
        Text('${value.round()}/5', style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _TelemetryCard({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF14161D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF222530)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: Color(0xFF8E93A4)),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF4F5F7),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFF1C1F2A),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _RingStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[400])),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _AppleRingsPainter extends CustomPainter {
  final double outerProgress;
  final double middleProgress;
  final double innerProgress;

  _AppleRingsPainter({
    required this.outerProgress,
    required this.middleProgress,
    required this.innerProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    _drawRing(canvas, center, size.width / 2 - 6, outerProgress, const Color(0xFFFA114F));
    _drawRing(canvas, center, size.width / 2 - 20, middleProgress, const Color(0xFFA78BFA));
    _drawRing(canvas, center, size.width / 2 - 34, innerProgress, const Color(0xFF00D4FF));
  }

  void _drawRing(Canvas canvas, Offset center, double radius, double progress, Color color) {
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;
    final fgPaint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.02, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AppleRingsPainter old) =>
      old.outerProgress != outerProgress || old.middleProgress != middleProgress;
}

class _MacroRing extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _MacroRing({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                backgroundColor: Colors.grey[800],
                color: color,
              ),
              Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ],
    );
  }
}


```

## lib\features\workout\workout_plan_screen.dart
```dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/json_exercise_loader.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/data/services/periodized_workout_engine.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/presentation/widgets/premium_card.dart';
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

  String _toTitleCase(String text) {
    return text.split(' ').map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
  }

  ExerciseItem _matchExercise(GeneratedExercise gen) {
    final words = gen.name.toLowerCase().split(RegExp(r'[^a-z]+')).where((w) => w.length > 3).toList();
    final isLeg = gen.name.toLowerCase().contains('squat') ||
        gen.name.toLowerCase().contains('leg') ||
        gen.name.toLowerCase().contains('deadlift') ||
        gen.name.toLowerCase().contains('rdl') ||
        gen.name.toLowerCase().contains('hip') ||
        gen.name.toLowerCase().contains('glute');
    for (final ex in _allExercises) {
      final lower = ex.name.toLowerCase();
      if (lower.contains('stretch')) continue;
      if (isLeg && !ex.muscleGroup.toLowerCase().contains('leg') && !ex.muscleGroup.toLowerCase().contains('waist')) continue;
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
      geekNote: 'Perform ${gen.sets} sets   ${gen.reps} reps (RIR ${gen.rir}).',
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
      backgroundColor: const Color(0xFF16181D),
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
                      child: const Text('-2.5 kg', style: TextStyle(color: Color(0xFFA78BFA))),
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
                      child: const Text('+2.5 kg', style: TextStyle(color: Color(0xFFA78BFA))),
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
      backgroundColor: const Color(0xFF0B0C0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0C0E),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan?.dayTitle ?? 'Active Recovery Day', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(
              plan != null ? 'Block ${plan.mesocycleBlock}   ${plan.phaseName}' : 'Rest & Hydration',
              style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Exercise Library (1324)',
            icon: const Icon(Icons.menu_book_rounded, color: Color(0xFFA78BFA)),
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
                _buildContextPanel(state),
                const SizedBox(height: 10),
                _buildReadinessBanner(state),
                const SizedBox(height: 10),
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

  Widget _buildContextPanel(AppState state) {
    return PremiumGlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'gym', label: Text('Gym', style: TextStyle(fontSize: 12))),
                    ButtonSegment(value: 'home', label: Text('Home', style: TextStyle(fontSize: 12))),
                  ],
                  selected: {state.location},
                  onSelectionChanged: (v) async {
                    await state.saveProfile(
                      gender: state.gender,
                      location: v.first,
                      goal: state.goal,
                      age: state.age,
                      heightCm: state.heightCm,
                      weightKg: state.weightKg,
                    );
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: state.experienceLevel,
                dropdownColor: const Color(0xFF16181D),
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'Beginner', child: Text('Beginner', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'Intermediate', child: Text('Intermediate', style: TextStyle(fontSize: 12))),
                  DropdownMenuItem(value: 'Pro', child: Text('Pro', style: TextStyle(fontSize: 12))),
                ],
                onChanged: (v) {
                  if (v != null) {
                    state.setExperienceAndReadiness(experience: v);
                    setState(() {});
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['In Rhythm', 'Break 1-2w', 'Break >2w', '2nd Day'].map((r) {
                final sel = state.readinessState == r;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(r, style: TextStyle(fontSize: 11, color: sel ? Colors.black : Colors.white)),
                    selected: sel,
                    selectedColor: AppTheme.primaryColor,
                    backgroundColor: const Color(0xFF0B0C0E),
                    onSelected: (_) {
                      state.setExperienceAndReadiness(readiness: r);
                      setState(() {});
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessBanner(AppState state) {
    final isSoft = state.experienceLevel == 'Beginner' || state.readinessState == 'Break >2w';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSoft
            ? const Color(0xFF8B5CF6).withValues(alpha: 0.14)
            : AppTheme.primaryColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSoft ? const Color(0xFF8B5CF6).withValues(alpha: 0.4) : AppTheme.primaryColor.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        isSoft
            ? '  Smooth Ramp-Up: weights -30%, 2 warmup sets, RIR 3 4 to protect joints.'
            : '  Battle Mode: CNS fresh. 1 warmup set (50%) and full progression!',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSoft ? const Color(0xFF8B5CF6) : AppTheme.primaryColor,
        ),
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
              backgroundColor: const Color(0xFF16181D),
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
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA78BFA).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Recovery & Rest Day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFA78BFA))),
          const SizedBox(height: 10),
          Text('  Daily Water Target: $dailyWater ml', style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          const Text('  Activity: 8,000 10,000 steps + 10 min light stretching', style: TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          const Text('  Focus: Sleep 7 9h and hit your daily protein target.', style: TextStyle(fontSize: 14)),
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
            color: const Color(0xFFA78BFA),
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
              subtitle: '${(waterProgress * 100).round()}%   every 12m',
              color: const Color(0xFFA78BFA),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricCard(
            title: 'Volume',
            value: '$totalSets sets',
            subtitle: '$firstReps reps   ${plan.phaseName}',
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
        color: const Color(0xFF16181D),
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
                    Text(_toTitleCase(ex.name), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      '${gen.tier.toUpperCase()}   ${gen.sets}   ${gen.reps}   RIR ${gen.rir}',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                    if (nextTarget != null)
                      Text('Target: $nextTarget', style: const TextStyle(color: AppTheme.primaryColor, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Machine Busy / Swap',
                icon: const Icon(Icons.swap_horiz_rounded, color: Color(0xFFA78BFA)),
                onPressed: () {
                  final alts = _allExercises
                      .where((e) => e.muscleGroup == ex.muscleGroup && e.id != ex.id)
                      .take(5)
                      .toList();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: const Color(0xFF16181D),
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
                      backgroundColor: const Color(0xFF16181D),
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
                            const Text('Mistakes to Avoid:', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6))),
                            const SizedBox(height: 4),
                            Text(ex.commonMistakes.join('   '), style: TextStyle(color: Colors.grey[300], fontSize: 13)),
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
                      idx == 0 ? 'Set 1 (Warmup)   ${gen.reps}' : 'Set ${idx + 1}   ${gen.reps}',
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
                        color: const Color(0xFF0B0C0E),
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
        color: const Color(0xFF16181D),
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


```

## lib\features\workout\biomechanics_diagram.dart
```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_drawing/path_drawing.dart';
import '../../core/presentation/theme/app_theme.dart';

///   deg  deg    deg   deg   MuscleMap       deg   
class BiomechanicsDiagram extends StatefulWidget {
  final String muscleGroup;
  final String forceVector;
  final bool compactSilhouetteOnly;

  const BiomechanicsDiagram({
    super.key,
    required this.muscleGroup,
    required this.forceVector,
    this.compactSilhouetteOnly = false,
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
    if (widget.compactSilhouetteOnly) {
      return SizedBox(
        width: 90,
        height: 190,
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
      );
    }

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
      ..color = AppTheme.primaryColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final hotPaint = Paint()
      ..color = AppTheme.primaryColor //  -      deg    deg
      ..style = PaintingStyle.fill;

    final synergistPaint = Paint()
      ..color = const Color(0xFF8B5CF6) //   deg     
      ..style = PaintingStyle.fill;

    final riskPaint = Paint()
      ..color = const Color(0xFFFF3B30) //   deg -  deg        deg
      ..style = PaintingStyle.fill;

    for (final entry in musclePaths.entries) {
      final isHot = _isHighlighted(entry.key);
      final isSynergist = !isHot && _isSynergist(entry.key);
      final isRisk = !isHot && !isSynergist && _isStabilizer(entry.key);
      final paint = isHot
          ? hotPaint
          : (isSynergist ? synergistPaint : (isRisk ? riskPaint : basePaint));
      for (final path in entry.value) {
        if (isHot) canvas.drawPath(path, hotGlowPaint);
        canvas.drawPath(path, paint);
        if (!isHot && !isSynergist && !isRisk) {
          canvas.drawPath(path, baseStrokePaint);
        }
      }
    }
    canvas.restore();

    //   deg    deg       deg
    final arrowPaint = Paint()
      ..color = const Color(0xFFA78BFA)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final ax = size.width - 10;
    if (targetMuscle.contains('back') || targetMuscle.contains('pull')) {
      canvas.drawLine(Offset(ax, 18), Offset(ax, 52), arrowPaint);
      canvas.drawLine(Offset(ax, 52), Offset(ax - 5, 45), arrowPaint);
      canvas.drawLine(Offset(ax, 52), Offset(ax + 5, 45), arrowPaint);
    } else {
      canvas.drawLine(Offset(ax, 52), Offset(ax, 18), arrowPaint);
      canvas.drawLine(Offset(ax, 18), Offset(ax - 5, 25), arrowPaint);
      canvas.drawLine(Offset(ax, 18), Offset(ax + 5, 25), arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnatomicalMusclePainter oldDelegate) => oldDelegate.targetMuscle != targetMuscle;
}


```

## lib\features\nutrition\nutrition_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/json_food_loader.dart';
import '../../core/data/datasources/local_food_datasource.dart';
import '../../core/data/services/smart_food_parser.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class _MealIngredient {
  final FoodItem food;
  final int grams;
  final int kcal;
  final int protein;
  final int fat;
  final int carbs;

  _MealIngredient({
    required this.food,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
  });
}

class _GeneratedMeal {
  final String title;
  final String tip;
  final List<_MealIngredient> items;

  _GeneratedMeal({required this.title, required this.tip, required this.items});

  int get totalKcal => items.fold(0, (s, i) => s + i.kcal);
  int get totalP => items.fold(0, (s, i) => s + i.protein);
  int get totalF => items.fold(0, (s, i) => s + i.fat);
  int get totalC => items.fold(0, (s, i) => s + i.carbs);
}

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final LocalFoodDataSource _foodDataSource = LocalFoodDataSource();
  final TextEditingController _scanController = TextEditingController();
  final List<FoodItem> _fridgeFoods = [];
  List<FoodItem> _usdaFoods = [];
  String _usdaQuery = '';
  String _selectedFoodTag = 'All';
  int _planningDays = 1;

  @override
  void initState() {
    super.initState();
    _fridgeFoods.addAll(_foodDataSource.getAll().where(
          (f) => f.id == 'chicken_breast' || f.id == 'buckwheat' || f.id == 'vegetables_mix' || f.id == 'olive_oil',
        ));
    JsonFoodLoader.loadUsdaFoods().then((list) {
      if (mounted) setState(() => _usdaFoods = list);
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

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

  void _parseAndAddFoods() {
    final foundIds = SmartFoodParser.parseInput(_scanController.text);
    if (foundIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching foods found. Try e.g. "chicken, rice, eggs".')),
      );
      return;
    }
    final all = _foodDataSource.getAll();
    setState(() {
      for (final id in foundIds) {
        final item = all.where((f) => f.id == id).firstOrNull;
        if (item != null && !_fridgeFoods.any((f) => f.id == item.id)) {
          _fridgeFoods.add(item);
        }
      }
      _scanController.clear();
    });
  }

  List<_GeneratedMeal> _buildSmartMeals(AppState state) {
    if (_fridgeFoods.isEmpty) return [];
    final proteins = _fridgeFoods.where((f) => f.proteinPer100g > 15).toList();
    final carbs = _fridgeFoods.where((f) => f.carbsPer100g > 20).toList();
    final fats = _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).toList();
    final veggies = _fridgeFoods.where((f) => f.caloriesPer100g < 60).toList();

    _GeneratedMeal buildMeal(String title, String tip, double share, {bool lowCarb = false}) {
      final remKcal = (state.targetCalories - state.consumedCaloriesToday).clamp(300.0, 5000.0);
      final ratio = state.targetCalories > 0 ? (remKcal / state.targetCalories) : 1.0;
      final tP = state.targetProteinG * ratio * share;
      final tC = state.targetCarbsG * ratio * share * (lowCarb ? 0.45 : 1.0);
      final tF = state.targetFatG * ratio * share;
      final List<_MealIngredient> items = [];

      if (proteins.isNotEmpty) {
        final f = proteins.first;
        final cappedP = tP.clamp(20.0, 50.0);
        final g = ((cappedP / f.proteinPer100g) * 100).clamp(60, 220).round();
        items.add(_calcIngredient(f, g));
      }
      if (carbs.isNotEmpty) {
        final f = carbs.first;
        final g = ((tC / f.carbsPer100g) * 100).clamp(30, 160).round();
        items.add(_calcIngredient(f, g));
      }
      if (fats.isNotEmpty) {
        final f = fats.first;
        final usedFat = items.fold<double>(0, (s, i) => s + i.fat);
        final remFat = (tF - usedFat).clamp(5, 25);
        final g = ((remFat / f.fatPer100g) * 100).clamp(5, 25).round();
        items.add(_calcIngredient(f, g));
      }
      if (veggies.isNotEmpty) {
        final f = veggies.first;
        final g = (state.goal == 'fatLoss' || !state.isTrainingDayToday) ? 200 : 150;
        items.add(_calcIngredient(f, g));
      }

      return _GeneratedMeal(title: title, tip: tip, items: items);
    }

    final meals = [
      buildMeal(
        'Meal 1: Pre-Workout Energy (35%)',
        'Complex carbs + lean protein fuel training performance.',
        0.35,
      ),
      buildMeal(
        'Meal 2: Post-Workout Recovery (40%)',
        'Max protein & carbs to trigger mTOR & refill glycogen.',
        0.40,
      ),
      buildMeal(
        'Meal 3: Evening Anti-Catabolic (25%)',
        'High protein, healthy fats & veggies with fewer carbs.',
        0.25,
        lowCarb: true,
      ),
    ];
    if (state.targetProteinG > 140) {
      meals.add(buildMeal(
        'Meal 4: Snack / Casein (Bedtime)',
        'Extra slow-digesting protein to hit >140g daily target.',
        0.15,
        lowCarb: true,
      ));
    }
    return meals;
  }

  _MealIngredient _calcIngredient(FoodItem f, int grams) {
    return _MealIngredient(
      food: f,
      grams: grams,
      kcal: ((f.caloriesPer100g * grams) / 100).round(),
      protein: ((f.proteinPer100g * grams) / 100).round(),
      fat: ((f.fatPer100g * grams) / 100).round(),
      carbs: ((f.carbsPer100g * grams) / 100).round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final meals = _buildSmartMeals(state);

        return Scaffold(
          backgroundColor: const Color(0xFF0B0C0E),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B0C0E),
            title: const Text('Nutrition & Meal Calculator'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMacroDashboard(state),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildScannerInputCard(),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildUsdaSearchCard(),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildFridgeBuilderCard(meals),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMacroDashboard(AppState state) {
    final targetKcal = state.targetCalories.round();
    final kcalProg = targetKcal > 0 ? (state.consumedCaloriesToday / targetKcal).clamp(0.0, 1.0) : 0.0;
    final dayLabel = state.isTrainingDayToday ? 'Training Day' : 'Rest Day';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${state.consumedCaloriesToday} / $targetKcal kcal',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  AppState.instance.toggleTrainingDay();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$dayLabel   ${state.goal}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Reset Today',
                icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.grey),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF16181D),
                      title: const Text('Reset Today?'),
                      content: const Text('Clear all logged calories and macros for today?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            AppState.instance.resetDailyMacros();
                            Navigator.pop(ctx);
                          },
                          child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: kcalProg,
            backgroundColor: Colors.grey[800],
            color: AppTheme.primaryColor,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MacroBar('Protein', state.consumedProteinToday, state.targetProteinG, AppTheme.primaryColor)),
              const SizedBox(width: 10),
              Expanded(child: _MacroBar('Fat', state.consumedFatToday, state.targetFatG, const Color(0xFF8B5CF6))),
              const SizedBox(width: 10),
              Expanded(child: _MacroBar('Carbs', state.consumedCarbsToday, state.targetCarbsG, const Color(0xFFA78BFA))),
            ],
          ),
          if (state.consumedCaloriesToday > targetKcal) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.shield_rounded, color: Color(0xFF8B5CF6)),
                label: Text(
                  'Activate Anti-Crash (+${state.consumedCaloriesToday - targetKcal} kcal   3 days)',
                  style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  state.activateAntiCrash(state.consumedCaloriesToday - targetKcal);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScannerInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.qr_code_scanner_rounded, color: Color(0xFFA78BFA)),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('USDA Database (${_usdaFoods.length} foods)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, color: Colors.white)),
              subtitle: Text(
                '${f.category} | ${f.caloriesPer100g.round()} kcal | P:${f.proteinPer100g.round()} F:${f.fatPer100g.round()} C:${f.carbsPer100g.round()}',
                style: const TextStyle(fontSize: 13, color: Color(0xFFA1A1AA)),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        if (!_fridgeFoods.any((item) => item.id == f.id)) {
                          _fridgeFoods.add(f);
                        }
                      });
                    },
                    child: const Text('+ Fridge', style: TextStyle(fontSize: 12, color: Color(0xFFA78BFA))),
                  ),
                  IconButton(
                    tooltip: 'Eat 100g',
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryColor),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      AppState.instance.addConsumedMacros(
                        kcal: f.caloriesPer100g.round(),
                        protein: f.proteinPer100g.round(),
                        fat: f.fatPer100g.round(),
                        carbs: f.carbsPer100g.round(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeBuilderCard(List<_GeneratedMeal> meals) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.kitchen_rounded, color: AppTheme.primaryColor),
                  SizedBox(width: 8),
                  Text('Smart Fridge Meal Builder', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ],
              ),
              TextButton.icon(
                icon: const Icon(Icons.shopping_cart_outlined, size: 16, color: Color(0xFFA78BFA)),
                label: const Text('7-Day List', style: TextStyle(fontSize: 12, color: Color(0xFFA78BFA))),
                onPressed: () {
                  final Map<String, int> totals = {};
                  for (final m in meals) {
                    for (final i in m.items) {
                      totals[i.food.name] = (totals[i.food.name] ?? 0) + (i.grams * 7);
                    }
                  }
                  final text = totals.entries.map((e) => '  ${e.key}: ${(e.value / 1000).toStringAsFixed(2)} kg').join('\n');
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF16181D),
                      title: const Text('7-Day Shopping List'),
                      content: Text(text.isEmpty ? 'Add foods to your fridge first.' : text),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: text));
                            Navigator.pop(ctx);
                          },
                          child: const Text('Copy'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('1 Day')),
              ButtonSegment(value: 3, label: Text('3 Days')),
              ButtonSegment(value: 7, label: Text('7 Days')),
            ],
            selected: {_planningDays},
            onSelectionChanged: (v) => setState(() => _planningDays = v.first),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _fridgeFoods.map((food) {
              return InputChip(
                label: Text(food.name),
                onDeleted: () => setState(() => _fridgeFoods.removeWhere((f) => f.id == food.id)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
          ...meals.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1F26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF262932)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            m.title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5A36),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            AppState.instance.addConsumedMacros(
                              kcal: m.totalKcal,
                              protein: m.totalP,
                              fat: m.totalF,
                              carbs: m.totalC,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logged ${m.totalKcal} kcal (P:${m.totalP}g F:${m.totalF}g C:${m.totalC}g)')),
                            );
                          },
                          child: const Text('Log Meal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF20232B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${m.totalKcal} kcal  |  P: ${m.totalP}g  |  F: ${m.totalF}g  |  C: ${m.totalC}g',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA78BFA),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(m.tip, style: const TextStyle(fontSize: 13.5, height: 1.45, color: Color(0xFFD4D4D8))),
                    const SizedBox(height: 10),
                    ...m.items.map(
                      (p) => Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${p.food.name} - ${p.grams}g (${p.kcal} kcal)',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
                                  ),
                                ),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Swap ingredient',
                                  icon: const Icon(Icons.autorenew_rounded, size: 18, color: Color(0xFFA78BFA)),
                                  onPressed: () {
                                    final alts = _foodDataSource
                                        .getAll()
                                        .where((f) => f.category == p.food.category && f.id != p.food.id)
                                        .toList();
                                    if (alts.isEmpty) return;
                                    final next = alts.first;
                                    setState(() {
                                      _fridgeFoods.removeWhere((f) => f.id == p.food.id);
                                      if (!_fridgeFoods.any((f) => f.id == next.id)) {
                                        _fridgeFoods.add(next);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Divider(color: Color(0xFF262932), height: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _MacroBar(this.label, this.current, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    final prog = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label $current/${target}g',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF4F4F5),
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: prog,
          backgroundColor: Colors.grey[800],
          color: color,
          minHeight: 7,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}


```

## lib\features\progress\progress_screen.dart
```dart
import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/presentation/widgets/premium_card.dart';
import '../../core/state/app_state.dart';
import '../workout/biomechanics_diagram.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final weeklyMuscleLoad = state.weeklyMuscleLoad;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Progress & Ranks'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStrengthRankCard(state.strengthRank, state.loggedSets.length),
              const SizedBox(height: 16),
              _buildTonnageCard(state.loggedSets),
              const SizedBox(height: 16),
              _buildMuscleHeatmapCard(weeklyMuscleLoad),
              const SizedBox(height: 16),
              _buildHistoryCard(state.loggedSets),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTonnageCard(List<LoggedSet> sets) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));

    double todayTonnage = 0;
    double weekTonnage = 0;
    double allTimeTonnage = 0;

    for (final s in sets) {
      final vol = s.weightKg * s.reps;
      allTimeTonnage += vol;
      if (s.timestamp.isAfter(weekAgo)) weekTonnage += vol;
      if (s.timestamp.isAfter(todayStart)) todayTonnage += vol;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Tonnage (kg)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TonnageStat('Today', '${todayTonnage.round()} kg', AppTheme.primaryColor),
                _TonnageStat('7 Days', '${weekTonnage.round()} kg', const Color(0xFFA78BFA)),
                _TonnageStat('All-Time', '${allTimeTonnage.round()} kg', const Color(0xFF8B5CF6)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthRankCard(String rank, int totalSets) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.military_tech_rounded, color: AppTheme.accentOrange, size: 28),
                const SizedBox(width: 8),
                Text(
                  'Strength Rank: $rank',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (totalSets / 30).clamp(0.05, 1.0),
              backgroundColor: Colors.grey[800],
              color: AppTheme.primaryColor,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              'Logged sets: $totalSets. Keep progressing to unlock the next rank!',
              style: TextStyle(color: Colors.grey[400], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleHeatmapCard(Map<String, double> load) {
    return PremiumGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Body Recovery & Muscle Load (8 Groups)',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                height: 190,
                child: BiomechanicsDiagram(
                  muscleGroup: 'chest',
                  forceVector: '',
                  compactSilhouetteOnly: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: load.entries.map((entry) {
                    final percent = (entry.value * 100).round();
                    final Color color;
                    final String status;
                    if (entry.value <= 0.35) {
                      color = AppTheme.primaryColor;
                      status = 'Ready';
                    } else if (entry.value <= 0.75) {
                      color = const Color(0xFFFF9F0A);
                      status = 'Recovering';
                    } else {
                      color = const Color(0xFFFA114F);
                      status = 'Rest Needed';
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text('$percent%   $status', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                          const SizedBox(height: 3),
                          LinearProgressIndicator(
                            value: entry.value,
                            backgroundColor: Colors.grey[800],
                            color: color,
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(List<LoggedSet> sets) {
    final recent = sets.reversed.take(10).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Workout History (Recent)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              Text('No sets logged yet. Start a workout!', style: TextStyle(color: Colors.grey[400]))
            else
              ...recent.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(s.exerciseName, overflow: TextOverflow.ellipsis)),
                      Text(
                        '${s.weightKg} kg   ${s.reps}',
                        style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TonnageStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TonnageStat(this.label, this.value, this.color);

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
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ],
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
            '2. mTORC1 Pathway: This mechanical signal activates the mTORC1 (mechanistic Target of Rapamycin Complex 1) pathway, which directly upregulates ribosomal biogenesis and muscle protein synthesis (MPS) for 24-48 hours.\n\n'
            '3. Practical Takeaway: Train within 1-3 reps of failure (RIR 1-3) on 10-20 weekly sets per muscle group. Chasing "the burn" with light weights is far less effective than progressive overload.',
      ),
      (
        tag: 'DIGESTION',
        title: 'Protein & Carb Digestion Biochemistry',
        summary: 'How food turns into muscle fuel: amino acids rebuild tissue while glucose refills glycogen.',
        geek: '1. Protein Breakdown: Digestion starts in the stomach where hydrochloric acid denatures proteins and pepsin cleaves them into polypeptides. In the small intestine, trypsin and chymotrypsin break them down into di/tripeptides and free amino acids.\n\n'
            '2. The Leucine Trigger: Leucine (~2.5-3g per meal, roughly 30-40g of complete protein) acts as the key that turns on MPS.\n\n'
            '3. Carbohydrates & Insulin: Starches break down into glucose, raising blood insulin. Insulin is strongly anti-catabolic: it inhibits muscle protein breakdown (MPB) and drives glucose into muscle glycogen stores.',
      ),
      (
        tag: 'BIOMECHANICS',
        title: 'Leverage, Moment Arm & Resistance Profile',
        summary: 'Changing bench angle or grip width shifts torque to different muscle fibers.',
        geek: '1. Torque Formula: Torque = Force x Moment Arm. Maximum mechanical tension on a muscle occurs when the line of force is perpendicular (90 deg) to the lever arm.\n\n'
            '2. Stretch-Mediated Hypertrophy: Training a muscle at long sarcomere lengths (the stretched bottom position of incline curls, RDLs, or overhead triceps extensions) stimulates longitudinal sarcomere addition.\n\n'
            '3. Joint Safety: Keep shoulder abduction at 45-60 deg during pressing to protect the anterior glenohumeral capsule and labrum.',
      ),
      (
        tag: 'FAT LOSS',
        title: 'Lipolysis & Preserving Muscle in a Deficit',
        summary: 'A 300-500 kcal deficit with 1.8-2.2 g/kg protein forces the body to burn fat instead of muscle.',
        geek: '1. Lipolysis: A caloric deficit lowers baseline insulin and elevates catecholamines (epinephrine/norepinephrine), activating hormone-sensitive lipase (HSL) to mobilize triglycerides from fat cells.\n\n'
            '2. Beta-Oxidation: Free fatty acids are transported via carnitine into mitochondria to be oxidized for ATP.\n\n'
            '3. Muscle Preservation: Keeping protein at 1.8-2.2 g/kg and maintaining heavy resistance training signals the body that muscle tissue is essential, preventing lean mass loss.',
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
                tag: 'BIO  |  $year',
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
              tag: 'STUDY  |  $year',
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

## lib\features\settings\profile_settings_screen.dart
```dart
import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late String _gender;
  late String _location;
  late String _goal;
  late double _age;
  late double _heightCm;
  late double _weightKg;

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    _gender = state.gender;
    _location = state.location;
    _goal = state.goal;
    _age = state.age;
    _heightCm = state.heightCm;
    _weightKg = state.weightKg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'male', label: Text('Male')),
              ButtonSegment(value: 'female', label: Text('Female')),
            ],
            selected: {_gender},
            onSelectionChanged: (v) => setState(() => _gender = v.first),
          ),
          const SizedBox(height: 16),
          const Text('Training Location', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'gym', label: Text('Gym')),
              ButtonSegment(value: 'home', label: Text('Home')),
            ],
            selected: {_location},
            onSelectionChanged: (v) => setState(() => _location = v.first),
          ),
          const SizedBox(height: 16),
          const Text('Primary Goal', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'hypertrophy', label: Text('Muscle')),
              ButtonSegment(value: 'fatLoss', label: Text('Fat Loss')),
              ButtonSegment(value: 'recomp', label: Text('Cut / Recomp')),
              ButtonSegment(value: 'balance', label: Text('Balance')),
            ],
            selected: {_goal},
            onSelectionChanged: (v) => setState(() => _goal = v.first),
          ),
          const SizedBox(height: 20),
          _buildSlider('Age', _age, 16, 70, (v) => setState(() => _age = v)),
          _buildSlider('Height (cm)', _heightCm, 140, 210, (v) => setState(() => _heightCm = v)),
          _buildSlider('Weight (kg)', _weightKg, 40, 150, (v) => setState(() => _weightKg = v)),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Test Mode: BioFit Pro Active', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Toggle to test Free vs Pro features'),
            activeColor: AppTheme.primaryColor,
            value: AppState.instance.isPro,
            onChanged: (v) async {
              await AppState.instance.setPro(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: () async {
              await AppState.instance.saveProfile(
                gender: _gender,
                location: _location,
                goal: _goal,
                age: _age,
                heightCm: _heightCm,
                weightKg: _weightKg,
              );
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 45,
          child: Text('${value.round()}', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

```


