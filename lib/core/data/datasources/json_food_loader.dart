import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'local_food_datasource.dart';

class JsonFoodLoader {
  static List<FoodItem>? _cached;

  static Future<List<FoodItem>> loadUsdaFoods() async {
    if (_cached != null) return _cached!;
    try {
      final raw = await rootBundle.loadString('assets/data/foods_usda_compact.json');
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      _cached = decoded.map((item) {
        final m = item as Map<String, dynamic>;
        final name = m['name'] as String? ?? 'Food';
        return FoodItem(
          id: name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'),
          name: name,
          category: m['category'] as String? ?? 'General',
          caloriesPer100g: (m['kcal'] as num? ?? 0).toDouble(),
          proteinPer100g: (m['protein'] as num? ?? 0).toDouble(),
          carbsPer100g: (m['carbs'] as num? ?? 0).toDouble(),
          fatPer100g: (m['fat'] as num? ?? 0).toDouble(),
        );
      }).toList();
      return _cached!;
    } catch (_) {
      return LocalFoodDataSource.foods;
    }
  }
}
