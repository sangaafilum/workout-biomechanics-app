import '../value_objects/index.dart';
import 'food.dart';

/// Приём пищи
class Meal {
  final String id;
  final String name;
  final MealType type;
  final DateTime time;
  final List<MealItem> items;
  final String? notes;
  final bool isLogged;

  Meal({
    required this.id,
    required this.name,
    required this.type,
    required this.time,
    required this.items,
    this.notes,
    this.isLogged = false,
  });

  MacroNutrients get totalMacros => items.fold(
    const MacroNutrients(protein: 0, carbs: 0, fats: 0),
    (sum, item) => sum + item.macros,
  );

  double get totalCalories => totalMacros.calories;
  double get proteinGrams => totalMacros.protein;
}

/// Позиция в приёме пищи
class MealItem {
  final String id;
  final Food food;
  final double grams;
  final bool isCooked;

  MealItem({
    required this.id,
    required this.food,
    required this.grams,
    this.isCooked = false,
  });

  MacroNutrients get macros => food.macrosFor(grams);
}

/// Рецепт
class Recipe {
  final String id;
  final String name;
  final String description;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final MacroNutrients macrosPerServing;
  final MealType suitableFor;
  final List<String> tags;
  final double costPerServing;
  final String? imageUrl;
  final double rating;
  final bool isVegetarian;
  final bool isVegan;
  final bool isGlutenFree;
  final bool isDairyFree;

  Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.macrosPerServing,
    required this.suitableFor,
    this.tags = const [],
    this.costPerServing = 0,
    this.imageUrl,
    this.rating = 0,
    this.isVegetarian = false,
    this.isVegan = false,
    this.isGlutenFree = false,
    this.isDairyFree = false,
  });

  double get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;
}

/// Ингредиент рецепта
class RecipeIngredient {
  final Food food;
  final double gramsRaw;
  final String? preparation;

  RecipeIngredient({
    required this.food,
    required this.gramsRaw,
    this.preparation,
  });

  MacroNutrients get macros => food.macrosFor(gramsRaw);
}