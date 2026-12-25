import 'package:flutter/material.dart';
import '../../core/data/datasources/json_food_loader.dart';
import '../../core/data/datasources/local_food_datasource.dart';
import '../../core/data/services/smart_food_parser.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final LocalFoodDataSource _foodDataSource = LocalFoodDataSource();
  final TextEditingController _scanController = TextEditingController();
  final Set<String> _selectedFridgeIds = {'chicken_breast', 'buckwheat', 'vegetables_mix'};
  List<FoodItem> _usdaFoods = [];
  String _usdaQuery = '';
  String _selectedFoodTag = 'All';

  bool _fuzzyMatch(String text, String query) {
    final t = text.toLowerCase();
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;
    if (t.contains(q)) return true;
    if (q.length >= 4 && t.contains(q.substring(0, q.length - 1))) return true;
    int qi = 0;
    for (int ti = 0; ti < t.length && qi < q.length; ti++) {
      if (t[ti] == q[qi]) qi++;
    }
    return qi == q.length;
  }

  @override
  void initState() {
    super.initState();
    JsonFoodLoader.loadUsdaFoods().then((list) {
      if (mounted) setState(() => _usdaFoods = list);
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  void _parseAndAddFoods() {
    final found = SmartFoodParser.parseInput(_scanController.text);
    if (found.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching foods found. Try e.g. "chicken, rice, eggs".')),
      );
      return;
    }
    setState(() {
      _selectedFridgeIds.addAll(found);
      _scanController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${found.length} item(s) to your Fridge!')),
    );
  }

  List<({String title, List<({FoodItem food, int grams, int kcal, int protein})> items})> _buildMealVariants(
    List<FoodItem> selected,
  ) {
    if (selected.isEmpty) return [];
    final baseMealKcal = AppState.instance.targetCalories / 3.0;

    List<({FoodItem food, int grams, int kcal, int protein})> calc(double multiplier) {
      final kcalPerItem = (baseMealKcal * multiplier) / selected.length;
      return selected.map((food) {
        final rawGrams = food.caloriesPer100g > 0 ? (kcalPerItem / food.caloriesPer100g) * 100 : 100;
        final grams = rawGrams.clamp(30, 350).round();
        final kcal = ((food.caloriesPer100g * grams) / 100).round();
        final protein = ((food.proteinPer100g * grams) / 100).round();
        return (food: food, grams: grams, kcal: kcal, protein: protein);
      }).toList();
    }

    return [
      (title: 'Variant 1: Optimal (${AppState.instance.goal})', items: calc(1.0)),
      (title: 'Variant 2: Light / Fat Loss (-20%)', items: calc(0.8)),
      (title: 'Variant 3: High Energy (+20%)', items: calc(1.2)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final foods = _foodDataSource.getAll();
    final selectedFoods = foods.where((f) => _selectedFridgeIds.contains(f.id)).toList();
    final variants = _buildMealVariants(selectedFoods);

    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final burnMins = state.extraBurnMinutesNeeded;

        return Scaffold(
          appBar: AppBar(title: const Text('Nutrition & Smart Fridge')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCalorieSynergyCard(state, burnMins),
              const SizedBox(height: 16),
              _buildScannerInputCard(),
              const SizedBox(height: 16),
              _buildUsdaSearchCard(),
              const SizedBox(height: 16),
              _buildFridgeBuilderCard(foods, variants),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalorieSynergyCard(AppState state, int burnMins) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Consumed Today: ${state.consumedCaloriesToday} / ${state.targetCalories.round()} kcal',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (burnMins > 0) ...[
              const SizedBox(height: 8),
              Text(
                '🔥 Workout Synergy: +$burnMins min brisk walk/cardio recommended to burn excess calories.',
                style: const TextStyle(color: AppTheme.accentOrange, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScannerInputCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.qr_code_scanner_rounded, color: AppTheme.secondaryColor),
                SizedBox(width: 8),
                Text('Receipt / Barcode / Quick Add', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _scanController,
              decoration: InputDecoration(
                hintText: 'Paste receipt text, barcode, or "chicken, rice"...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle_rounded, color: AppTheme.primaryColor),
                  onPressed: _parseAndAddFoods,
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _parseAndAddFoods(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsdaSearchCard() {
    const foodTags = ['All', 'Fruit', 'Vegetable', 'Poultry', 'Beef', 'Dairy', 'Cereal'];
    final matches = (_usdaQuery.isEmpty && _selectedFoodTag == 'All')
        ? <FoodItem>[]
        : _usdaFoods
            .where((f) {
              final matchesTag = _selectedFoodTag == 'All' ||
                  f.category.toLowerCase().contains(_selectedFoodTag.toLowerCase());
              final matchesQuery = _usdaQuery.isEmpty ||
                  _fuzzyMatch(f.name, _usdaQuery) ||
                  _fuzzyMatch(f.category, _usdaQuery);
              return matchesTag && matchesQuery;
            })
            .take(50)
            .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'USDA Database (${_usdaFoods.length} foods • Goal: ${AppState.instance.goal})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Smart search (e.g. "chiken", "aple", "beef")...',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _usdaQuery = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: foodTags.map((tag) {
                  final selected = _selectedFoodTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                      onSelected: (_) => setState(() => _selectedFoodTag = tag),
                    ),
                  );
                }).toList(),
              ),
            ),
            ...matches.map(
              (f) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${f.category} • ${f.caloriesPer100g.round()} kcal / 100g'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryColor),
                  onPressed: () {
                    AppState.instance.addConsumedCalories(f.caloriesPer100g.round());
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Logged 100g ${f.name} (${f.caloriesPer100g.round()} kcal)')),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFridgeBuilderCard(
    List<FoodItem> allFoods,
    List<({String title, List<({FoodItem food, int grams, int kcal, int protein})> items})> variants,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.kitchen_rounded, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text('Smart Fridge Builder', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allFoods.map((food) {
                final isSelected = _selectedFridgeIds.contains(food.id);
                return FilterChip(
                  label: Text(food.name),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryColor.withOpacity(0.25),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedFridgeIds.add(food.id);
                      } else {
                        _selectedFridgeIds.remove(food.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ...variants.map((v) {
              final totalKcal = v.items.fold<int>(0, (s, p) => s + p.kcal);
              final totalP = v.items.fold<int>(0, (s, p) => s + p.protein);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${v.title} ($totalKcal kcal • ${totalP}g P)',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            AppState.instance.addConsumedCalories(totalKcal);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logged $totalKcal kcal!')),
                            );
                          },
                          child: const Text('Log Meal'),
                        ),
                      ],
                    ),
                    ...v.items.map((p) => Text('• ${p.food.name}: ${p.grams} g (${p.kcal} kcal)')),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
