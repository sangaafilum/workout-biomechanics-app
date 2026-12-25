import '../entities/user.dart';
import '../entities/nutrition.dart';
import '../value_objects/index.dart';

/// Нутрициологическая модель для генерации планов питания
class NutritionModel {
  static DailyMealPlan generateDailyPlan({
    required UserProfile user,
    required DateTime date,
    required List<Food> availableFoods,
    required List<Recipe> availableRecipes,
    int mealsPerDay = 4,
    double? budgetLimit,
  }) {
    final targetMacros = user.targetMacros;
    final targetCalories = user.targetCalories;
    final mealDistribution = _calculateMealDistribution(user, mealsPerDay);

    final meals = <Meal>[];
    double remainingProtein = targetMacros.protein;
    double remainingCarbs = targetMacros.carbs;
    double remainingFats = targetMacros.fats;

    for (int i = 0; i < mealsPerDay; i++) {
      final mealType = MealType.values[i % MealType.values.length];
      final mealCalories = targetCalories * mealDistribution[i];
      final mealProtein = remainingProtein * mealDistribution[i];
      final mealCarbs = remainingCarbs * mealDistribution[i];
      final mealFats = remainingFats * mealDistribution[i];

      final meal = _buildMeal(
        type: mealType,
        targetCalories: mealCalories,
        targetProtein: mealProtein,
        targetCarbs: mealCarbs,
        targetFats: mealFats,
        availableFoods: availableFoods,
        availableRecipes: availableRecipes,
        user: user,
        budgetLimit: budgetLimit,
      );

      meals.add(meal);
      remainingProtein -= meal.totalMacros.protein;
      remainingCarbs -= meal.totalMacros.carbs;
      remainingFats -= meal.totalMacros.fats;
    }

    return DailyMealPlan(date: date, meals: meals, targetMacros: targetMacros);
  }

  static List<double> _calculateMealDistribution(UserProfile user, int meals) {
    if (user.primaryGoal == Goal.hypertrophy) {
      if (meals == 4) return [0.25, 0.3, 0.25, 0.2];
      if (meals == 5) return [0.2, 0.25, 0.25, 0.2, 0.1];
      if (meals == 6) return [0.18, 0.22, 0.2, 0.2, 0.12, 0.08];
    }
    if (user.primaryGoal == Goal.fatLoss) {
      if (meals == 3) return [0.35, 0.4, 0.25];
      if (meals == 4) return [0.3, 0.3, 0.25, 0.15];
      if (meals == 5) return [0.25, 0.25, 0.2, 0.2, 0.1];
    }
    return List.filled(meals, 1.0 / meals);
  }
}