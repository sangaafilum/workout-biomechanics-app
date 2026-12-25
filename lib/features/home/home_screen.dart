import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/presentation/theme/app_theme.dart';
import '../../core/state/app_state.dart';
import '../settings/profile_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _sleepQuality = 4;
  double _muscleSoreness = 2;
  double _stressLevel = 2;

  bool get _needsDeload => _sleepQuality <= 2 || _muscleSoreness >= 4 || _stressLevel >= 4;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return Scaffold(
          appBar: AppBar(
            title: const Text('BioFit   Today'),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildProfileBanner(context, state),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Switch to Workouts tab to start your 5-set session!')),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text("Start Today's Workout", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 16),
              _buildDailyMacrosCard(context, state),
              const SizedBox(height: 16),
              _buildRecoveryCheckIn(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileBanner(BuildContext context, AppState state) {
    final locLabel = state.location == 'gym' ? 'Gym' : 'Home';
    final goalLabel = state.goal == 'hypertrophy'
        ? 'Muscle'
        : (state.goal == 'fatLoss' ? 'Fat Loss' : 'Balance');

    return GestureDetector(
      onTap: () => _showQuickSwitchSheet(context, state),
      child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.22),
            AppTheme.secondaryColor.withOpacity(0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: AppTheme.primaryColor,
            child: Icon(Icons.bolt_rounded, color: Colors.black, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mode: $locLabel   $goalLabel',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.weightKg.round()} kg   ${state.heightCm.round()} cm   BMR ${state.bmr.round()} (Rest)',
                  style: TextStyle(color: Colors.grey[300], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  void _showQuickSwitchSheet(BuildContext context, AppState state) {
    String loc = state.location;
    String goal = state.goal;
    double weight = state.weightKg;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16181D),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Switch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'gym', label: Text('Gym')),
                  ButtonSegment(value: 'home', label: Text('Home')),
                ],
                selected: {loc},
                onSelectionChanged: (v) => setModal(() => loc = v.first),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'hypertrophy', label: Text('Muscle')),
                  ButtonSegment(value: 'fatLoss', label: Text('Fat Loss')),
                  ButtonSegment(value: 'balance', label: Text('Balance')),
                ],
                selected: {goal},
                onSelectionChanged: (v) => setModal(() => goal = v.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Weight: '),
                  Expanded(
                    child: Slider(
                      value: weight,
                      min: 40,
                      max: 150,
                      divisions: 110,
                      onChanged: (v) => setModal(() => weight = v),
                    ),
                  ),
                  Text('${weight.round()} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.black),
                  onPressed: () async {
                    await state.saveProfile(
                      gender: state.gender,
                      location: loc,
                      goal: goal,
                      age: state.age,
                      heightCm: state.heightCm,
                      weightKg: weight,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyMacrosCard(BuildContext context, AppState state) {
    final calProg = state.targetCalories > 0
        ? (state.consumedCaloriesToday / state.targetCalories).clamp(0.0, 1.0)
        : 0.0;
    final protProg = state.targetProteinG > 0
        ? (state.consumedProteinToday / state.targetProteinG).clamp(0.0, 1.0)
        : 0.0;
    final readinessScore = (((_sleepQuality * 20) + ((6 - _muscleSoreness) * 15) + ((6 - _stressLevel) * 15)) / 2.5)
        .round()
        .clamp(35, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF14161D),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF222530)),
          ),
          child: Text(
            'BIO-READINESS SCORE   $readinessScore%   ${_needsDeload ? "DELOAD" : "OPTIMAL"}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: _needsDeload ? const Color(0xFFFF4D6D) : const Color(0xFFA78BFA),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _TelemetryCard(
                label: 'CALORIES',
                value: '${state.consumedCaloriesToday} / ${state.targetCalories.round()}',
                progress: calProg,
                color: const Color(0xFFFF4D6D),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TelemetryCard(
                label: 'PROTEIN',
                value: '${state.consumedProteinToday} / ${state.targetProteinG}g',
                progress: protProg,
                color: const Color(0xFFA78BFA),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TelemetryCard(
                label: 'HYDRATION',
                value: '1500 / ${state.dailyWaterTargetMl}',
                progress: 0.65,
                color: const Color(0xFF00E5C3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecoveryCheckIn(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.favorite_rounded, color: AppTheme.primaryColor),
                SizedBox(width: 8),
                Text('Recovery Check-In', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Rate your state before training. Poor sleep or high soreness auto-reduces workout volume by 20% (Deload).',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
            const SizedBox(height: 12),
            _buildSlider('Sleep Quality', _sleepQuality, (v) {
              setState(() => _sleepQuality = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            _buildSlider('Soreness', _muscleSoreness, (v) {
              setState(() => _muscleSoreness = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            _buildSlider('Stress Level', _stressLevel, (v) {
              setState(() => _stressLevel = v);
              AppState.instance.setDeload(_needsDeload);
            }),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _needsDeload
                    ? AppTheme.accentOrange.withOpacity(0.15)
                    : AppTheme.primaryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _needsDeload
                    ? '  Low recovery detected. Workout volume reduced by 20% (Deload).'
                    : '  Recovery is optimal. Train with full progression.',
                style: TextStyle(
                  color: _needsDeload ? AppTheme.accentOrange : AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(
          child: Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            label: value.round().toString(),
            onChanged: onChanged,
          ),
        ),
        Text('${value.round()}/5', style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _TelemetryCard({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF14161D),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF222530)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.0, color: Color(0xFF8E93A4)),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF4F5F7),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFF1C1F2A),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _RingStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[400])),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _AppleRingsPainter extends CustomPainter {
  final double outerProgress;
  final double middleProgress;
  final double innerProgress;

  _AppleRingsPainter({
    required this.outerProgress,
    required this.middleProgress,
    required this.innerProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    _drawRing(canvas, center, size.width / 2 - 6, outerProgress, const Color(0xFFFA114F));
    _drawRing(canvas, center, size.width / 2 - 20, middleProgress, const Color(0xFFA78BFA));
    _drawRing(canvas, center, size.width / 2 - 34, innerProgress, const Color(0xFF00D4FF));
  }

  void _drawRing(Canvas canvas, Offset center, double radius, double progress, Color color) {
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;
    final fgPaint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.02, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AppleRingsPainter old) =>
      old.outerProgress != outerProgress || old.middleProgress != middleProgress;
}

class _MacroRing extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _MacroRing({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                backgroundColor: Colors.grey[800],
                color: color,
              ),
              Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ],
    );
  }
}

