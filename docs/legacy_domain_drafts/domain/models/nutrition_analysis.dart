import '../entities/user.dart';
import '../entities/nutrition.dart';
import '../value_objects/index.dart';

/// Анализ качества дня питания
class NutritionAnalysis {
  final double overallScore;
  final double proteinScore;
  final double carbsScore;
  final double fatsScore;
  final double calorieScore;
  final double adherence;
  final List<String> recommendations;

  NutritionAnalysis({
    required this.overallScore,
    required this.proteinScore,
    required this.carbsScore,
    required this.fatsScore,
    required this.calorieScore,
    required this.adherence,
    required this.recommendations,
  });

  String get grade {
    if (overallScore >= 0.9) return 'A+';
    if (overallScore >= 0.8) return 'A';
    if (overallScore >= 0.7) return 'B';
    if (overallScore >= 0.6) return 'C';
    return 'D';
  }
}

class NutritionAnalyzer {
  static NutritionAnalysis analyzeDailyIntake({
    required DailyMealPlan plan,
    required UserProfile user,
  }) {
    final actual = plan.actualMacros;
    final target = plan.targetMacros;

    final proteinScore = _macroScore(actual.protein, target.protein, isProtein: true);
    final carbsScore = _macroScore(actual.carbs, target.carbs);
    final fatsScore = _macroScore(actual.fats, target.fats);
    final calorieScore = _macroScore(actual.calories, target.calories);

    final overall = (proteinScore * 0.4 + carbsScore * 0.2 + fatsScore * 0.2 + calorieScore * 0.2);

    return NutritionAnalysis(
      overallScore: overall,
      proteinScore: proteinScore,
      carbsScore: carbsScore,
      fatsScore: fatsScore,
      calorieScore: calorieScore,
      adherence: plan.adherence,
      recommendations: _generateRecommendations(actual, target, user),
    );
  }

  static double _macroScore(double actual, double target, {bool isProtein = false}) {
    if (target == 0) return 1.0;
    final ratio = actual / target;

    if (isProtein) {
      if (ratio >= 1.0) return 1.0;
      return ratio.clamp(0, 1);
    }

    if (ratio >= 0.9 && ratio <= 1.1) return 1.0;
    if (ratio >= 0.8 && ratio <= 1.2) return 0.8;
    if (ratio >= 0.7 && ratio <= 1.3) return 0.6;
    return 0.3;
  }

  static List<String> _generateRecommendations(
    MacroNutrients actual, MacroNutrients target, UserProfile user) {
    final recs = <String>[];

    if (actual.protein < target.protein * 0.9) {
      recs.add('Добавьте ${(target.protein - actual.protein).toStringAsFixed(0)}г белка (яйца, курица, протеин, творог)');
    }
    if (actual.calories > target.calories * 1.15) {
      recs.add('Превышение калорий на ${((actual.calories / target.calories - 1) * 100).toStringAsFixed(0)}%. Уменьшите порции углеводов/жиров');
    }
    if (actual.calories < target.calories * 0.85) {
      recs.add('Недополучение калорий. Добавьте орехи, авокадо или оливковое масло');
    }
    if (actual.fiber < 25) {
      recs.add('Мало волокон (${actual.fiber.toStringAsFixed(0)}г). Добавьте овощи, ягоды, бобовые');
    }

    return recs;
  }
}