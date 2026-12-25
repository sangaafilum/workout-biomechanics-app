/// Локальная модель продукта для «Конструктора из холодильника» и КБЖУ
class FoodItem {
  final String id;
  final String name;
  final String category; // 'Белок', 'Углеводы', 'Жиры', 'Овощи'
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final List<String> substituteIds; // Умные замены («не люблю гречку»)

  const FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.substituteIds = const [],
  });
}

class LocalFoodDataSource {
  static const List<FoodItem> foods = [
    FoodItem(
      id: 'chicken_breast',
      name: 'Chicken Breast',
      category: 'Белок',
      caloriesPer100g: 113,
      proteinPer100g: 23.6,
      carbsPer100g: 0.0,
      fatPer100g: 1.9,
      substituteIds: ['turkey_breast', 'egg_whites', 'cottage_cheese'],
    ),
    FoodItem(
      id: 'turkey_breast',
      name: 'Turkey Fillet',
      category: 'Белок',
      caloriesPer100g: 104,
      proteinPer100g: 21.6,
      carbsPer100g: 0.5,
      fatPer100g: 1.5,
      substituteIds: ['chicken_breast', 'cottage_cheese'],
    ),
    FoodItem(
      id: 'eggs',
      name: 'Whole Eggs',
      category: 'Белок',
      caloriesPer100g: 155,
      proteinPer100g: 12.6,
      carbsPer100g: 0.7,
      fatPer100g: 11.5,
      substituteIds: ['cottage_cheese', 'chicken_breast'],
    ),
    FoodItem(
      id: 'cottage_cheese',
      name: 'Cottage Cheese 5%',
      category: 'Белок',
      caloriesPer100g: 121,
      proteinPer100g: 17.2,
      carbsPer100g: 1.8,
      fatPer100g: 5.0,
      substituteIds: ['eggs', 'chicken_breast'],
    ),
    FoodItem(
      id: 'buckwheat',
      name: 'Buckwheat (dry)',
      category: 'Углеводы',
      caloriesPer100g: 330,
      proteinPer100g: 12.6,
      carbsPer100g: 62.0,
      fatPer100g: 3.3,
      substituteIds: ['rice', 'oatmeal', 'pasta'],
    ),
    FoodItem(
      id: 'rice',
      name: 'Rice (dry)',
      category: 'Углеводы',
      caloriesPer100g: 344,
      proteinPer100g: 6.7,
      carbsPer100g: 78.9,
      fatPer100g: 0.7,
      substituteIds: ['buckwheat', 'pasta'],
    ),
    FoodItem(
      id: 'oatmeal',
      name: 'Oatmeal (dry)',
      category: 'Углеводы',
      caloriesPer100g: 352,
      proteinPer100g: 12.3,
      carbsPer100g: 59.5,
      fatPer100g: 6.2,
      substituteIds: ['buckwheat', 'rice'],
    ),
    FoodItem(
      id: 'pasta',
      name: 'Durum Pasta',
      category: 'Углеводы',
      caloriesPer100g: 350,
      proteinPer100g: 12.0,
      carbsPer100g: 71.0,
      fatPer100g: 1.5,
      substituteIds: ['buckwheat', 'rice'],
    ),
    FoodItem(
      id: 'olive_oil',
      name: 'Olive Oil',
      category: 'Жиры',
      caloriesPer100g: 884,
      proteinPer100g: 0,
      carbsPer100g: 0,
      fatPer100g: 99.8,
    ),
    FoodItem(
      id: 'vegetables_mix',
      name: 'Fresh Vegetables',
      category: 'Овощи',
      caloriesPer100g: 25,
      proteinPer100g: 1.2,
      carbsPer100g: 4.5,
      fatPer100g: 0.2,
    ),
  ];

  List<FoodItem> getAll() => foods;
}
