// Nutrition value objects

/// Макронутриенты
class MacroNutrients {
  final double protein;    // г
  final double carbs;      // г
  final double fats;       // г
  final double fiber;      // г
  final double alcohol;    // г

  const MacroNutrients({
    required this.protein,
    required this.carbs,
    required this.fats,
    this.fiber = 0,
    this.alcohol = 0,
  });

  double get calories => protein * 4 + carbs * 4 + fats * 9 + fiber * 2 + alcohol * 7;

  double get proteinPercent => calories > 0 ? (protein * 4 / calories) * 100 : 0;
  double get carbsPercent => calories > 0 ? (carbs * 4 / calories) * 100 : 0;
  double get fatsPercent => calories > 0 ? (fats * 9 / calories) * 100 : 0;

  MacroNutrients operator +(MacroNutrients other) => MacroNutrients(
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fats: fats + other.fats,
    fiber: fiber + other.fiber,
    alcohol: alcohol + other.alcohol,
  );

  MacroNutrients operator *(double factor) => MacroNutrients(
    protein: protein * factor,
    carbs: carbs * factor,
    fats: fats * factor,
    fiber: fiber * factor,
    alcohol: alcohol * factor,
  );

  @override
  String toString() => 'P:${protein.toStringAsFixed(1)}g C:${carbs.toStringAsFixed(1)}g F:${fats.toStringAsFixed(1)}g = ${calories.toStringAsFixed(0)}kcal';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MacroNutrients &&
          runtimeType == other.runtimeType &&
          protein == other.protein &&
          carbs == other.carbs &&
          fats == other.fats &&
          fiber == other.fiber &&
          alcohol == other.alcohol;

  @override
  int get hashCode => Object.hash(protein, carbs, fats, fiber, alcohol);
}

/// Микрнутриенты (витамины, минералы)
class MicroNutrients {
  final Map<String, double> values; // название -> количество (мг/мкг)

  const MicroNutrients(this.values);

  double? get(String key) => values[key];

  MicroNutrients operator +(MicroNutrients other) => MicroNutrients(
    Map.from(values)..addEntries(other.values.entries.map((e) => MapEntry(e.key, (values[e.key] ?? 0) + e.value))),
  );
}

/// Приём пищи
enum MealType {
  breakfast,
  lunch,
  dinner,
  preWorkout,
  postWorkout,
  snack,
  beforeBed,
}

/// Тип диеты / подхода к питанию
enum DietApproach {
  flexible,           // Гибкое питание (IIFYM)
  cleanEating,        // Чистое питание
  keto,               // Кетогенная
  paleo,              // Палео
  mediterranean,      // Средиземноморская
  intermittentFasting, // Интервальное голодание
  carbCycling,        // Карбо-циклинг
  verticalDiet,       // Вертикальная диета (Stan Efferding)
  renaissancePeriodization, // RP Diet
  custom,             // Пользовательская
}

/// Качество продукта (для рекомендаций)
enum FoodQuality {
  optimal,      // Лучший выбор
  good,         // Хороший выбор
  acceptable,   // Допустимо
  limited,      // Ограничить
  avoid,        // Избегать
}

/// Источник белка
enum ProteinSource {
  // Animal
  wheyIsolate,
  wheyConcentrate,
  casein,
  eggWhite,
  wholeEgg,
  chickenBreast,
  turkeyBreast,
  leanBeef,
  fishWhite,
  fishFatty,
  greekYogurt,
  cottageCheese,
  // Plant
  soyIsolate,
  peaProtein,
  riceProtein,
  hempProtein,
  tofu,
  tempeh,
  seitan,
  legumes,
  quinoa,
}

/// Тип углеводов
enum CarbType {
  fast,       // Быстрые (сахара, белый рис)
  medium,     // Средние (овсянка, гречка)
  slow,       // Медленные (картофель, макароны твердых сортов)
  fibrous,    // Волокнистые (овощи, зелёные)
}

/// Тип жиров
enum FatType {
  saturated,       // Насыщенные
  monounsaturated, // Одноненасыщенные (оливковое масло, авокадо)
  polyunsaturated, // Многоненасыщенные (омега-3, орехи)
  trans,           // Трансжиры (избегать)
  mct,             // MCT (кокосовое масло)
}