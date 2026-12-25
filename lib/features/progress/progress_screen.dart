import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/presentation/widgets/premium_card.dart';
import '../../core/state/app_state.dart';
import '../workout/biomechanics_diagram.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final weeklyMuscleLoad = state.weeklyMuscleLoad;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Progress & Ranks'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStrengthRankCard(state.strengthRank, state.loggedSets.length),
              const SizedBox(height: 16),
              _buildTonnageCard(state.loggedSets),
              const SizedBox(height: 16),
              _buildMuscleHeatmapCard(weeklyMuscleLoad),
              const SizedBox(height: 16),
              _buildHistoryCard(state.loggedSets),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTonnageCard(List<LoggedSet> sets) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));

    double todayTonnage = 0;
    double weekTonnage = 0;
    double allTimeTonnage = 0;

    for (final s in sets) {
      final vol = s.weightKg * s.reps;
      allTimeTonnage += vol;
      if (s.timestamp.isAfter(weekAgo)) weekTonnage += vol;
      if (s.timestamp.isAfter(todayStart)) todayTonnage += vol;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Tonnage (kg)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TonnageStat('Today', '${todayTonnage.round()} kg', AppTheme.primaryColor),
                _TonnageStat('7 Days', '${weekTonnage.round()} kg', const Color(0xFFA78BFA)),
                _TonnageStat('All-Time', '${allTimeTonnage.round()} kg', const Color(0xFF8B5CF6)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthRankCard(String rank, int totalSets) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.military_tech_rounded, color: AppTheme.accentOrange, size: 28),
                const SizedBox(width: 8),
                Text(
                  'Strength Rank: $rank',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: (totalSets / 30).clamp(0.05, 1.0),
              backgroundColor: Colors.grey[800],
              color: AppTheme.primaryColor,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              'Logged sets: $totalSets. Keep progressing to unlock the next rank!',
              style: TextStyle(color: Colors.grey[400], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleHeatmapCard(Map<String, double> load) {
    return PremiumGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Body Recovery & Muscle Load (8 Groups)',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                height: 190,
                child: BiomechanicsDiagram(
                  muscleGroup: 'chest',
                  forceVector: '',
                  compactSilhouetteOnly: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: load.entries.map((entry) {
                    final percent = (entry.value * 100).round();
                    final Color color;
                    final String status;
                    if (entry.value <= 0.35) {
                      color = AppTheme.primaryColor;
                      status = 'Ready';
                    } else if (entry.value <= 0.75) {
                      color = const Color(0xFFFF9F0A);
                      status = 'Recovering';
                    } else {
                      color = const Color(0xFFFA114F);
                      status = 'Rest Needed';
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                              Text('$percent%   $status', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                            ],
                          ),
                          const SizedBox(height: 3),
                          LinearProgressIndicator(
                            value: entry.value,
                            backgroundColor: Colors.grey[800],
                            color: color,
                            minHeight: 5,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(List<LoggedSet> sets) {
    final recent = sets.reversed.take(10).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Workout History (Recent)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              Text('No sets logged yet. Start a workout!', style: TextStyle(color: Colors.grey[400]))
            else
              ...recent.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(s.exerciseName, overflow: TextOverflow.ellipsis)),
                      Text(
                        '${s.weightKg} kg   ${s.reps}',
                        style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TonnageStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TonnageStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ],
    );
  }
}

