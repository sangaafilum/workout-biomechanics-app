import '../entities/user.dart';
import '../value_objects/index.dart';

/// Научная модель жиросжигания
class FatLossModel {
  /// Расчёт скорости потери веса (кг/неделю)
  static double predictWeeklyWeightLoss({
    required UserProfile user,
    required double calorieDeficit,
    required double proteinIntake,
    required int trainingDaysPerWeek,
    required double neatFactor, // 1.0 = сидячий, 1.5 = активный
    double adherence = 1.0,
  }) {
    // Базовая потеря веса от дефицита (7700 ккал = 1 кг жира)
    // Но тело адаптируется: NEAT падает, TEF меняется
    final theoreticalLoss = (calorieDeficit * 7) / 7700;

    // Адаптивная термогенез (метаболическая адаптация)
    // ~10-15% снижения EE на 10% потери веса
    final adaptationFactor = 1.0 - (user.weightKg * 0.1 / 7700) * 0.12;

    // TEF (Thermic Effect of Food) — белок даёт 20-30% TEF
    final tefBonus = (proteinIntake / user.weightKg - 1.5) * 0.02; // бонус за высокий белок
    final tefFactor = (1.0 + tefBonus).clamp(0.95, 1.1);

    // Тренировки сохраняют LBM, увеличивают расход
    final trainingFactor = 1.0 + (trainingDaysPerWeek * 0.03);

    // NEAT фактор
    final neatAdj = neatFactor.clamp(0.8, 1.5);

    final weeklyLoss = theoreticalLoss * adaptationFactor * tefFactor * trainingFactor * neatAdj * adherence;

    // Безопасные границы
    return weeklyLoss.clamp(0.25, 1.0); // 0.25-1 кг/неделю
  }

  /// Прогноз сохранения LBM (Lean Body Mass) при дефиците
  static double predictLBMRetention({
    required UserProfile user,
    required double calorieDeficit,
    required double proteinIntake,
    required int resistanceTrainingDays,
    required double trainingIntensity, // средний RPE
    double sleepHours = 8,
    double stressLevel = 5, // 1-10
  }) {
    // Базовая потеря LBM при дефиците без тренировок ~25% от потери веса
    double lbmLossPercent = 0.25;

    // Белок — главный фактор сохранения
    final proteinPerKg = proteinIntake / user.weightKg;
    if (proteinPerKg >= 2.5) lbmLossPercent *= 0.3;
    else if (proteinPerKg >= 2.0) lbmLossPercent *= 0.5;
    else if (proteinPerKg >= 1.6) lbmLossPercent *= 0.7;
    else if (proteinPerKg >= 1.2) lbmLossPercent *= 0.9;

    // Силовые тренировки
    if (resistanceTrainingDays >= 4) lbmLossPercent *= 0.4;
    else if (resistanceTrainingDays >= 3) lbmLossPercent *= 0.6;
    else if (resistanceTrainingDays >= 2) lbmLossPercent *= 0.8;

    // Интенсивность
    if (trainingIntensity >= 8) lbmLossPercent *= 0.8;
    else if (trainingIntensity >= 7) lbmLossPercent *= 0.9;

    // Сон
    if (sleepHours < 6) lbmLossPercent *= 1.3;
    else if (sleepHours < 7) lbmLossPercent *= 1.15;
    else if (sleepHours >= 8) lbmLossPercent *= 0.9;

    // Стресс (кортизол)
    if (stressLevel > 7) lbmLossPercent *= 1.2;
    else if (stressLevel > 5) lbmLossPercent *= 1.1;

    // Генетический/возрастной фактор
    if (user.age > 40) lbmLossPercent *= 1.1;
    if (user.age > 50) lbmLossPercent *= 1.2;

    return (1.0 - lbmLossPercent).clamp(0.5, 1.0); // доля сохранённого LBM
  }

  /// Рекомендуемый дефицит для цели
  static double recommendedDeficit({
    required UserProfile user,
    required double targetWeeklyLoss,
  }) {
    // Обратный расчёт с запасом на адаптацию
    double deficit = (targetWeeklyLoss * 7700) / 7 * 1.15; // +15% на адаптацию

    // Максимально безопасный дефицит
    final maxDeficit = user.tdee * 0.3; // не более 30% от TDEE
    final minDeficit = user.tdee * 0.1; // не менее 10%

    return deficit.clamp(minDeficit, maxDeficit);
  }

  /// Оценка метаболической адаптации через время
  static double metabolicAdaptationAfterWeeks({
    required UserProfile user,
    required int weeks,
    required double avgDeficit,
  }) {
    // Примерная формула: ~5-10% снижение RMR на 10% потери веса
    final totalDeficit = avgDeficit * 7 * weeks;
    final weightLost = totalDeficit / 7700;
    final weightLostPercent = weightLost / user.weightKg;

    return 1.0 - (weightLostPercent * 0.7).clamp(0.0, 0.15);
  }

  /// Стратегия диет-брейка / рефида
  static DietBreakStrategy recommendDietBreak({
    required int weeksInDeficit,
    required double currentBodyFat,
    required double adaptationLevel, // 0-1
  }) {
    if (weeksInDeficit < 8) return DietBreakStrategy.none;
    if (weeksInDeficit < 12 && adaptationLevel < 0.05) return DietBreakStrategy.refeedDays;
    if (weeksInDeficit < 16) return DietBreakStrategy.weeklyRefeed;
    return DietBreakStrategy.fullDietBreak;
  }
}

enum DietBreakStrategy {
  none,           // Продолжать дефицит
  refeedDays,     // 1-2 дня в неделю на TDEE (углеводы)
  weeklyRefeed,   // 2 дня рефида
  fullDietBreak,  // 1-2 недели на maintien
}