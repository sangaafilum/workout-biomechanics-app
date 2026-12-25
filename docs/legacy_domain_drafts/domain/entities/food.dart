import '../value_objects/index.dart';

/// Продукт питания
class Food {
  final String id;
  final String name;
  final String brand;
  final String barcode;
  final MacroNutrients macrosPer100g;
  final MicroNutrients microsPer100g;
  final FoodQuality quality;
  final List<String> tags;
  final List<String> allergens;
  final double pricePerKg;
  final int shelfLifeDays;
  final String? imageUrl;
  final bool isVerified;

  Food({
    required this.id,
    required this.name,
    this.brand = '',
    this.barcode = '',
    required this.macrosPer100g,
    required this.microsPer100g,
    required this.quality,
    this.tags = const [],
    this.allergens = const [],
    this.pricePerKg = 0,
    this.shelfLifeDays = 0,
    this.imageUrl,
    this.isVerified = false,
  });

  MacroNutrients macrosFor(double grams) => macrosPer100g * (grams / 100);

  MicroNutrients microsFor(double grams) => MicroNutrients(
    Map.from(microsPer100g.values.map((k, v) => MapEntry(k, v * grams / 100))),
  );

  double scoreForGoal(Goal goal, Gender gender) {
    double score = 0;

    final proteinPerKcal = macrosPer100g.protein * 4 / macrosPer100g.calories;
    switch (goal) {
      case Goal.hypertrophy:
        score += proteinPerKcal * 50;
        break;
      case Goal.fatLoss:
        score += proteinPerKcal * 80;
        score += (1 - macrosPer100g.calories / 400) * 30;
        break;
      case Goal.balance:
        score += proteinPerKcal * 40;
        break;
    }

    switch (quality) {
      case FoodQuality.optimal:
        score += 20;
        break;
      case FoodQuality.good:
        score += 10;
        break;
      case FoodQuality.acceptable:
        score += 0;
        break;
      case FoodQuality.limited:
        score -= 10;
        break;
      case FoodQuality.avoid:
        score -= 50;
        break;
    }

    score += (macrosPer100g.fiber / macrosPer100g.calories) * 100;

    return score.clamp(-100, 100);
  }
}