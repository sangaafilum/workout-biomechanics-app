import 'package:flutter/material.dart';
import '../../core/data/datasources/json_exercise_loader.dart';
import '../../core/data/datasources/local_exercise_datasource.dart';
import '../../core/data/services/workout_generator_service.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';
import 'active_workout_sheet.dart';
import 'animated_exercise_preview.dart';
import 'biomechanics_diagram.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final LocalExerciseDataSource _fallbackSource = LocalExerciseDataSource();
  List<ExerciseItem> _allExercises = [];
  bool _isLoading = true;
  String _selectedLocation = 'gym'; // 'gym' | 'home'
  String _searchQuery = '';
  String _activePlanName = 'Auto Plan';
  final TextEditingController _customPlanNameCtrl = TextEditingController();
  final Set<String> _customSelectedIds = {};
  String _customSearch = '';

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    final loaded = await JsonExerciseLoader.loadFromAssets();
    if (!mounted) return;
    setState(() {
      _allExercises = loaded;
      _isLoading = false;
    });
  }

  bool _smartSplitOnly = false;
  int _selectedDayIndex = DateTime.now().weekday - 1; // 0=Mon..6=Sun

  List<ExerciseItem> get _filteredExercises {
    final list = _allExercises.where((e) {
      final matchesLocation = e.location == _selectedLocation || e.location == 'both';
      final matchesQuery = _searchQuery.isEmpty ||
          e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.muscleGroup.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesLocation && matchesQuery;
    }).toList();
    return _smartSplitOnly ? list.take(5).toList() : list.take(60).toList();
  }

  void _showAlternatives(ExerciseItem exercise) {
    final alternatives = _fallbackSource.getAlternatives(exercise.id);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Machine busy? Alternative for: ${exercise.name}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (alternatives.isEmpty)
                const Text('Use search to find a similar exercise for the same muscle group.')
              else
                ...alternatives.map(
                  (alt) => ListTile(
                    leading: const Icon(Icons.swap_horiz_rounded, color: AppTheme.primaryColor),
                    title: Text(alt.name),
                    subtitle: Text('${alt.muscleGroup}   ${alt.equipment.join(", ")}'),
                    onTap: () => Navigator.pop(context),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _filteredExercises;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0C0E),
        title: Text('Exercise Library (${_allExercises.length})'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gym', label: Text('Gym')),
                ButtonSegment(value: 'home', label: Text('Home')),
              ],
              selected: {_selectedLocation},
              onSelectionChanged: (val) => setState(() => _selectedLocation = val.first),
            ),
          ),
        ],
      ),
      body: _buildLibraryTab(exercises),
    );
  }

  Widget _buildTrainingPlanTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
    }
    final state = AppState.instance;
    final plan = WorkoutGeneratorService.generateToday(
      goal: state.goal,
      gender: state.gender,
      location: _selectedLocation,
      weightKg: state.weightKg,
      isDeload: state.isDeload,
      weekNumber: state.currentWeek,
      allExercises: _allExercises,
    );

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final isTrainingDay = _selectedDayIndex == 0 || _selectedDayIndex == 2 || _selectedDayIndex == 4;
    final tomorrowIndex = (DateTime.now().weekday) % 7;
    final isTomorrowTraining = tomorrowIndex == 0 || tomorrowIndex == 2 || tomorrowIndex == 4;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            itemBuilder: (context, idx) {
              final selected = _selectedDayIndex == idx;
              final active = idx == 0 || idx == 2 || idx == 4;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${days[idx]}${active ? "  " : ""}'),
                  selected: selected,
                  selectedColor: AppTheme.primaryColor.withValues(alpha: 0.25),
                  onSelected: (_) => setState(() => _selectedDayIndex = idx),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        if (isTomorrowTraining)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              '  Reminder: Workout scheduled for tomorrow! Prepare your gear & water.',
              style: TextStyle(color: AppTheme.secondaryColor, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        if (!isTrainingDay)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Rest & Recovery Day. Focus on sleep, hydration, and protein intake.'),
            ),
          )
        else ...[
          Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.splitTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                const SizedBox(height: 8),
                Text('Schedule: Mon   Wed   Fri (Auto-shifts if missed)', style: TextStyle(color: Colors.grey[300], fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppTheme.secondaryColor),
                    const SizedBox(width: 4),
                    Text('~${plan.estimatedMinutes} min     ', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Icon(Icons.water_drop_outlined, size: 16, color: Colors.lightBlueAccent),
                    const SizedBox(width: 4),
                    Text('${plan.hydrationMl} ml water', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...plan.exercises.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(p.exercise.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${p.sets} sets   ${p.reps} reps   Rest ${p.restSeconds}s'),
              trailing: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppTheme.darkSurface,
                    builder: (_) => ActiveWorkoutSheet(exercise: p.exercise),
                  );
                },
                child: const Text('Start'),
              ),
            ),
          ),
        ),
        ],
      ],
    );
  }

  Widget _buildCustomPlansTab() {
    final matches = _allExercises
        .where((e) => _customSearch.isEmpty || e.name.toLowerCase().contains(_customSearch.toLowerCase()))
        .take(25)
        .toList();
    final estMinutes = ((_customSelectedIds.length * 5 * 90) / 60).ceil() + 5;
    final estWater = (AppState.instance.weightKg * 11).round().clamp(500, 1500);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create Custom Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                const SizedBox(height: 10),
                TextField(
                  controller: _customPlanNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Plan Name (e.g. Upper Body Power)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Selected: ${_customSelectedIds.length} exercises   ~$estMinutes min   $estWater ml water',
                  style: const TextStyle(color: AppTheme.secondaryColor, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search exercises to add...',
                    prefixIcon: Icon(Icons.search_rounded),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _customSearch = v),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
                  onPressed: () async {
                    final name = _customPlanNameCtrl.text.trim();
                    if (name.isEmpty || _customSelectedIds.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enter a plan name and select at least 1 exercise.')),
                      );
                      return;
                    }
                    await AppState.instance.addCustomPlan(
                      name,
                      _customSelectedIds.map((id) => {'id': id, 'sets': 4, 'restSeconds': 60, 'supersetWithNext': false}).toList(),
                    );
                    setState(() {
                      _activePlanName = name;
                      _customPlanNameCtrl.clear();
                      _customSelectedIds.clear();
                    });
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saved "$name" to Training Plans!')),
                    );
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Custom Plan'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ...matches.map((ex) {
          final checked = _customSelectedIds.contains(ex.id);
          return CheckboxListTile(
            value: checked,
            activeColor: AppTheme.primaryColor,
            title: Text(ex.name),
            subtitle: Text('${ex.muscleGroup}   ${ex.equipment.join(", ")}'),
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  _customSelectedIds.add(ex.id);
                } else {
                  _customSelectedIds.remove(ex.id);
                }
              });
            },
          );
        }),
      ],
    );
  }

  Widget _buildLibraryTab(List<ExerciseItem> exercises) {
    return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search exercise or muscle...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppTheme.darkCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(color: AppTheme.primaryColor),
          if (AppState.instance.isDeload)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentOrange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '  Deload Active: Volume reduced by 20% based on your recovery check-in.',
                style: TextStyle(color: AppTheme.accentOrange, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final ex = exercises[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ex.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Chip(
                              label: Text(ex.muscleGroup, style: const TextStyle(fontSize: 12)),
                              backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        BiomechanicsDiagram(
                          muscleGroup: ex.muscleGroup,
                          forceVector: ex.forceVector,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Mistakes: ${ex.commonMistakes.join("   ")}',
                          style: const TextStyle(color: AppTheme.accentOrange, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: const Text(
                            'Biomechanics / Instructions & GIF',
                            style: TextStyle(fontSize: 13, color: AppTheme.secondaryColor),
                          ),
                          children: [
                            if (ex.imageUrls.isNotEmpty) ...[
                              Align(
                                alignment: Alignment.centerLeft,
                                child: AnimatedExercisePreview(imageUrls: ex.imageUrls),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(ex.geekNote, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _showAlternatives(ex),
                              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                              label: const Text('Machine Busy'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: AppTheme.darkSurface,
                                  builder: (_) => ActiveWorkoutSheet(exercise: ex),
                                );
                              },
                              icon: const Icon(Icons.play_arrow_rounded, size: 18),
                              label: const Text('Start Set'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
  }
}

