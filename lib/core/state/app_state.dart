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
      return '${last.weightKg + 2.5} kg × 8–10';
    }
    return '${last.weightKg} kg × ${last.reps + 1}';
  }
}
