import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/datasources/json_food_loader.dart';
import '../../core/data/datasources/local_food_datasource.dart';
import '../../core/data/services/smart_food_parser.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';

class _MealIngredient {
  final FoodItem food;
  final int grams;
  final int kcal;
  final int protein;
  final int fat;
  final int carbs;

  _MealIngredient({
    required this.food,
    required this.grams,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
  });
}

class _GeneratedMeal {
  final String title;
  final String tip;
  final List<_MealIngredient> items;

  _GeneratedMeal({required this.title, required this.tip, required this.items});

  int get totalKcal => items.fold(0, (s, i) => s + i.kcal);
  int get totalP => items.fold(0, (s, i) => s + i.protein);
  int get totalF => items.fold(0, (s, i) => s + i.fat);
  int get totalC => items.fold(0, (s, i) => s + i.carbs);
}

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final LocalFoodDataSource _foodDataSource = LocalFoodDataSource();
  final TextEditingController _scanController = TextEditingController();
  final List<FoodItem> _fridgeFoods = [];
  List<FoodItem> _usdaFoods = [];
  String _usdaQuery = '';
  String _selectedFoodTag = 'All';
  int _planningDays = 1;

  @override
  void initState() {
    super.initState();
    _fridgeFoods.addAll(_foodDataSource.getAll().where(
          (f) => f.id == 'chicken_breast' || f.id == 'buckwheat' || f.id == 'vegetables_mix' || f.id == 'olive_oil',
        ));
    JsonFoodLoader.loadUsdaFoods().then((list) {
      if (mounted) setState(() => _usdaFoods = list);
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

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

  void _parseAndAddFoods() {
    final foundIds = SmartFoodParser.parseInput(_scanController.text);
    if (foundIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching foods found. Try e.g. "chicken, rice, eggs".')),
      );
      return;
    }
    final all = _foodDataSource.getAll();
    setState(() {
      for (final id in foundIds) {
        final item = all.where((f) => f.id == id).firstOrNull;
        if (item != null && !_fridgeFoods.any((f) => f.id == item.id)) {
          _fridgeFoods.add(item);
        }
      }
      _scanController.clear();
    });
  }

  List<_GeneratedMeal> _buildSmartMeals(AppState state) {
    if (_fridgeFoods.isEmpty) return [];
    final proteins = _fridgeFoods.where((f) => f.proteinPer100g > 15).toList();
    final carbs = _fridgeFoods.where((f) => f.carbsPer100g > 20).toList();
    final fats = _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).toList();
    final veggies = _fridgeFoods.where((f) => f.caloriesPer100g < 60).toList();

    _GeneratedMeal buildMeal(String title, String tip, double share, {bool lowCarb = false}) {
      final remKcal = (state.targetCalories - state.consumedCaloriesToday).clamp(300.0, 5000.0);
      final ratio = state.targetCalories > 0 ? (remKcal / state.targetCalories) : 1.0;
      final tP = state.targetProteinG * ratio * share;
      final tC = state.targetCarbsG * ratio * share * (lowCarb ? 0.45 : 1.0);
      final tF = state.targetFatG * ratio * share;
      final List<_MealIngredient> items = [];

      if (proteins.isNotEmpty) {
        final f = proteins.first;
        final cappedP = tP.clamp(20.0, 50.0);
        final g = ((cappedP / f.proteinPer100g) * 100).clamp(60, 220).round();
        items.add(_calcIngredient(f, g));
      }
      if (carbs.isNotEmpty) {
        final f = carbs.first;
        final g = ((tC / f.carbsPer100g) * 100).clamp(30, 160).round();
        items.add(_calcIngredient(f, g));
      }
      if (fats.isNotEmpty) {
        final f = fats.first;
        final usedFat = items.fold<double>(0, (s, i) => s + i.fat);
        final remFat = (tF - usedFat).clamp(5, 25);
        final g = ((remFat / f.fatPer100g) * 100).clamp(5, 25).round();
        items.add(_calcIngredient(f, g));
      }
      if (veggies.isNotEmpty) {
        final f = veggies.first;
        final g = (state.goal == 'fatLoss' || !state.isTrainingDayToday) ? 200 : 150;
        items.add(_calcIngredient(f, g));
      }

      return _GeneratedMeal(title: title, tip: tip, items: items);
    }

    final meals = [
      buildMeal(
        'Meal 1: Pre-Workout Energy (35%)',
        'Complex carbs + lean protein fuel training performance.',
        0.35,
      ),
      buildMeal(
        'Meal 2: Post-Workout Recovery (40%)',
        'Max protein & carbs to trigger mTOR & refill glycogen.',
        0.40,
      ),
      buildMeal(
        'Meal 3: Evening Anti-Catabolic (25%)',
        'High protein, healthy fats & veggies with fewer carbs.',
        0.25,
        lowCarb: true,
      ),
    ];
    if (state.targetProteinG > 140) {
      meals.add(buildMeal(
        'Meal 4: Snack / Casein (Bedtime)',
        'Extra slow-digesting protein to hit >140g daily target.',
        0.15,
        lowCarb: true,
      ));
    }
    return meals;
  }

  _MealIngredient _calcIngredient(FoodItem f, int grams) {
    return _MealIngredient(
      food: f,
      grams: grams,
      kcal: ((f.caloriesPer100g * grams) / 100).round(),
      protein: ((f.proteinPer100g * grams) / 100).round(),
      fat: ((f.fatPer100g * grams) / 100).round(),
      carbs: ((f.carbsPer100g * grams) / 100).round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final meals = _buildSmartMeals(state);

        return Scaffold(
          backgroundColor: const Color(0xFF0B0C0E),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B0C0E),
            title: const Text('Nutrition & Meal Calculator'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMacroDashboard(state),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildScannerInputCard(),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildUsdaSearchCard(),
              const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
              _buildFridgeBuilderCard(meals),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMacroDashboard(AppState state) {
    final targetKcal = state.targetCalories.round();
    final kcalProg = targetKcal > 0 ? (state.consumedCaloriesToday / targetKcal).clamp(0.0, 1.0) : 0.0;
    final dayLabel = state.isTrainingDayToday ? 'Training Day' : 'Rest Day';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${state.consumedCaloriesToday} / $targetKcal kcal',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  AppState.instance.toggleTrainingDay();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$dayLabel   ${state.goal}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Reset Today',
                icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.grey),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF16181D),
                      title: const Text('Reset Today?'),
                      content: const Text('Clear all logged calories and macros for today?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            AppState.instance.resetDailyMacros();
                            Navigator.pop(ctx);
                          },
                          child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: kcalProg,
            backgroundColor: Colors.grey[800],
            color: AppTheme.primaryColor,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MacroBar('Protein', state.consumedProteinToday, state.targetProteinG, AppTheme.primaryColor)),
              const SizedBox(width: 10),
              Expanded(child: _MacroBar('Fat', state.consumedFatToday, state.targetFatG, const Color(0xFF8B5CF6))),
              const SizedBox(width: 10),
              Expanded(child: _MacroBar('Carbs', state.consumedCarbsToday, state.targetCarbsG, const Color(0xFFA78BFA))),
            ],
          ),
          if (state.consumedCaloriesToday > targetKcal) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.shield_rounded, color: Color(0xFF8B5CF6)),
                label: Text(
                  'Activate Anti-Crash (+${state.consumedCaloriesToday - targetKcal} kcal   3 days)',
                  style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  state.activateAntiCrash(state.consumedCaloriesToday - targetKcal);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScannerInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.qr_code_scanner_rounded, color: Color(0xFFA78BFA)),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('USDA Database (${_usdaFoods.length} foods)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, color: Colors.white)),
              subtitle: Text(
                '${f.category} | ${f.caloriesPer100g.round()} kcal | P:${f.proteinPer100g.round()} F:${f.fatPer100g.round()} C:${f.carbsPer100g.round()}',
                style: const TextStyle(fontSize: 13, color: Color(0xFFA1A1AA)),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        if (!_fridgeFoods.any((item) => item.id == f.id)) {
                          _fridgeFoods.add(f);
                        }
                      });
                    },
                    child: const Text('+ Fridge', style: TextStyle(fontSize: 12, color: Color(0xFFA78BFA))),
                  ),
                  IconButton(
                    tooltip: 'Eat 100g',
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.primaryColor),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      AppState.instance.addConsumedMacros(
                        kcal: f.caloriesPer100g.round(),
                        protein: f.proteinPer100g.round(),
                        fat: f.fatPer100g.round(),
                        carbs: f.carbsPer100g.round(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFridgeBuilderCard(List<_GeneratedMeal> meals) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252A37)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.kitchen_rounded, color: AppTheme.primaryColor),
                  SizedBox(width: 8),
                  Text('Smart Fridge Meal Builder', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ],
              ),
              TextButton.icon(
                icon: const Icon(Icons.shopping_cart_outlined, size: 16, color: Color(0xFFA78BFA)),
                label: const Text('7-Day List', style: TextStyle(fontSize: 12, color: Color(0xFFA78BFA))),
                onPressed: () {
                  final Map<String, int> totals = {};
                  for (final m in meals) {
                    for (final i in m.items) {
                      totals[i.food.name] = (totals[i.food.name] ?? 0) + (i.grams * 7);
                    }
                  }
                  final text = totals.entries.map((e) => '  ${e.key}: ${(e.value / 1000).toStringAsFixed(2)} kg').join('\n');
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF16181D),
                      title: const Text('7-Day Shopping List'),
                      content: Text(text.isEmpty ? 'Add foods to your fridge first.' : text),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: text));
                            Navigator.pop(ctx);
                          },
                          child: const Text('Copy'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('1 Day')),
              ButtonSegment(value: 3, label: Text('3 Days')),
              ButtonSegment(value: 7, label: Text('7 Days')),
            ],
            selected: {_planningDays},
            onSelectionChanged: (v) => setState(() => _planningDays = v.first),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _fridgeFoods.map((food) {
              return InputChip(
                label: Text(food.name),
                onDeleted: () => setState(() => _fridgeFoods.removeWhere((f) => f.id == food.id)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty ||
              _fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty ||
              _fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty ||
              _fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Missing Groceries ($_planningDays-Day Plan)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 4),
                  if (_fridgeFoods.where((f) => f.proteinPer100g > 15).isEmpty)
                    Text('  Protein (Chicken/Eggs): ~${(0.6 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.carbsPer100g > 20).isEmpty)
                    Text('  Complex Carbs (Buckwheat/Rice): ~${(0.3 * _planningDays).toStringAsFixed(1)} kg'),
                  if (_fridgeFoods.where((f) => f.fatPer100g > 15 && f.proteinPer100g <= 15).isEmpty)
                    Text('  Healthy Fats (Olive Oil/Nuts): ~${(40 * _planningDays)} g'),
                  if (_fridgeFoods.where((f) => f.caloriesPer100g < 60).isEmpty)
                    Text('  Fresh Veggies: ~${(0.5 * _planningDays).toStringAsFixed(1)} kg'),
                ],
              ),
            ),
          ...meals.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1F26),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF262932)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            m.title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5A36),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            AppState.instance.addConsumedMacros(
                              kcal: m.totalKcal,
                              protein: m.totalP,
                              fat: m.totalF,
                              carbs: m.totalC,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Logged ${m.totalKcal} kcal (P:${m.totalP}g F:${m.totalF}g C:${m.totalC}g)')),
                            );
                          },
                          child: const Text('Log Meal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF20232B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${m.totalKcal} kcal  |  P: ${m.totalP}g  |  F: ${m.totalF}g  |  C: ${m.totalC}g',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA78BFA),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(m.tip, style: const TextStyle(fontSize: 13.5, height: 1.45, color: Color(0xFFD4D4D8))),
                    const SizedBox(height: 10),
                    ...m.items.map(
                      (p) => Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${p.food.name} - ${p.grams}g (${p.kcal} kcal)',
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
                                  ),
                                ),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'Swap ingredient',
                                  icon: const Icon(Icons.autorenew_rounded, size: 18, color: Color(0xFFA78BFA)),
                                  onPressed: () {
                                    final alts = _foodDataSource
                                        .getAll()
                                        .where((f) => f.category == p.food.category && f.id != p.food.id)
                                        .toList();
                                    if (alts.isEmpty) return;
                                    final next = alts.first;
                                    setState(() {
                                      _fridgeFoods.removeWhere((f) => f.id == p.food.id);
                                      if (!_fridgeFoods.any((f) => f.id == next.id)) {
                                        _fridgeFoods.add(next);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Divider(color: Color(0xFF262932), height: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _MacroBar(this.label, this.current, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    final prog = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label $current/${target}g',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF4F4F5),
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: prog,
          backgroundColor: Colors.grey[800],
          color: color,
          minHeight: 7,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}

