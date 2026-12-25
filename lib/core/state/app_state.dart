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
  bool _hasSeenTour = false;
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

  Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isOnboarded = false;
    _consumedCaloriesToday = 0;
    _consumedProteinToday = 0;
    _consumedFatToday = 0;
    _consumedCarbsToday = 0;
    _rolloverExcessKcal = 0;
    _loggedSets = [];
    _customPlans = [];
    _currentWeek = 1;
    notifyListeners();
  }
  bool get isDeload => _isDeload;
  bool get isPro => _isPro;
  bool get hasSeenTour => _hasSeenTour;

  Future<void> markTourSeen() async {
    _hasSeenTour = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenTour', true);
    notifyListeners();
  }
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
