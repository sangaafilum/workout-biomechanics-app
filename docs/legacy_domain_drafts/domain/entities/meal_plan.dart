import '../value_objects/index.dart';
import 'user.dart';
import 'meal.dart';

/// План питания на день/неделю
class MealPlan {
  final String id;
  final String name;
  final UserProfile user;
  final Goal goal;
  final int daysCount;
  final List<DailyMealPlan> days;
  final MacroNutrients targetMacros;
  final double targetCalories;
  final double budgetPerDay;
  final DateTime createdAt;

  MealPlan({
    required this.id,
    required this.name,
    required this.user,
    required this.goal,
    required this.daysCount,
    required this.days,
    required this.targetMacros,
    required this.targetCalories,
    this.budgetPerDay = 0,
    required this.createdAt,
  });

  double get averageAdherence {
    if (days.isEmpty) return 0;
    return days.map((d) => d.adherence).reduce((a, b) => a + b) / days.length;
  }
}

/// План на день
class DailyMealPlan {
  final DateTime date;
  final List<Meal> meals;
  final MacroNutrients targetMacros;

  DailyMealPlan({
    required this.date,
    required this.meals,
    required this.targetMacros,
  });

  MacroNutrients get actualMacros => meals.fold(
    const MacroNutrients(protein: 0, carbs: 0, fats: 0),
    (sum, m) => sum + m.totalMacros,
  );

  double get adherence {
    final actual = actualMacros;
    final proteinDiff = (actual.protein - targetMacros.protein).abs() / targetMacros.protein;
    final carbsDiff = (actual.carbs - targetMacros.carbs).abs() / targetMacros.carbs;
    final fatsDiff = (actual.fats - targetMacros.fats).abs() / targetMacros.fats;
    return 1.0 - (proteinDiff + carbsDiff + fatsDiff) / 3.0;
  }

  double get calorieAdherence => actualMacros.calories / targetMacros.calories;
}