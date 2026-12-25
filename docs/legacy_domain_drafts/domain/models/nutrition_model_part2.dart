import '../entities/user.dart';
import '../entities/nutrition.dart';
import '../value_objects/index.dart';

/// Вспомогательные методы для NutritionModel
extension NutritionModelHelpers on NutritionModel {
  static Meal _buildMeal({
    required MealType type,
    required double targetCalories,
    required double targetProtein,
    required double targetCarbs,
    required double targetFats,
    required List<Food> availableFoods,
    required List<Recipe> availableRecipes,
    required UserProfile user,
    double? budgetLimit,
  }) {
    final items = <MealItem>[];
    double currentCalories = 0;
    double currentProtein = 0;
    double currentCarbs = 0;
    double currentFats = 0;

    final suitableFoods = availableFoods
        .where((f) => !user.foodAllergies.any((a) => f.name.toLowerCase().contains(a.toLowerCase())))
        .where((f) => !user.foodDislikes.any((d) => f.name.toLowerCase().contains(d.toLowerCase())))
        .toList();

    suitableFoods.sort((a, b) => b.scoreForGoal(user.primaryGoal, user.gender)
        .compareTo(a.scoreForGoal(user.primaryGoal, user.gender)));

    for (final food in suitableFoods) {
      if (currentCalories >= targetCalories * 0.95) break;
      if (items.length >= 5) break;

      double grams = _calculateOptimalGrams(
        food: food,
        remainingCalories: targetCalories - currentCalories,
        remainingProtein: targetProtein - currentProtein,
        remainingCarbs: targetCarbs - currentCarbs,
        remainingFats: targetFats - currentFats,
      );

      if (grams < 10) continue;

      items.add(MealItem(
        id: '${food.id}_${DateTime.now().millisecondsSinceEpoch}',
        food: food,
        grams: grams,
      ));

      currentCalories += food.macrosFor(grams).calories;
      currentProtein += food.macrosFor(grams).protein;
      currentCarbs += food.macrosFor(grams).carbs;
      currentFats += food.macrosFor(grams).fats;
    }

    return Meal(
      id: '${type.name}_${DateTime.now().millisecondsSinceEpoch}',
      name: _mealName(type),
      type: type,
      time: _mealTime(type),
      items: items,
    );
  }

  static double _calculateOptimalGrams({
    required Food food,
    required double remainingCalories,
    required double remainingProtein,
    required double remainingCarbs,
    required double remainingFats,
  }) {
    double gramsByCalories = (remainingCalories / food.macrosPer100g.calories) * 100;
    double gramsByProtein = remainingProtein > 0
        ? (remainingProtein / food.macrosPer100g.protein) * 100
        : double.infinity;
    double gramsByCarbs = remainingCarbs > 0
        ? (remainingCarbs / food.macrosPer100g.carbs) * 100
        : double.infinity;
    double gramsByFats = remainingFats > 0
        ? (remainingFats / food.macrosPer100g.fats) * 100
        : double.infinity;

    double grams = [gramsByCalories, gramsByProtein, gramsByCarbs, gramsByFats]
        .where((g) => g.isFinite)
        .reduce((a, b) => a < b ? a : b);

    return grams.clamp(20, 300);
  }

  static String _mealName(MealType type) {
    switch (type) {
      case MealType.breakfast: return 'Завтрак';
      case MealType.lunch: return 'Обед';
      case MealType.dinner: return 'Ужин';
      case MealType.preWorkout: return 'Перед тренировкой';
      case MealType.postWorkout: return 'После тренировки';
      case MealType.snack: return 'Перекус';
      case MealType.beforeBed: return 'Перед сном';
    }
  }

  static DateTime _mealTime(MealType type) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    switch (type) {
      case MealType.breakfast: return base.add(const Duration(hours: 8));
      case MealType.lunch: return base.add(const Duration(hours: 13));
      case MealType.preWorkout: return base.add(const Duration(hours: 17));
      case MealType.postWorkout: return base.add(const Duration(hours: 19));
      case MealType.dinner: return base.add(const Duration(hours: 20));
      case MealType.snack: return base.add(const Duration(hours: 16));
      case MealType.beforeBed: return base.add(const Duration(hours: 22));
    }
  }
}