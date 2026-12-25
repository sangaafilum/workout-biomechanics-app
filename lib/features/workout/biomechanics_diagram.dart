import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_drawing/path_drawing.dart';
import '../../core/presentation/theme/app_theme.dart';

///   deg  deg    deg   deg   MuscleMap       deg   
class BiomechanicsDiagram extends StatefulWidget {
  final String muscleGroup;
  final String forceVector;
  final bool compactSilhouetteOnly;

  const BiomechanicsDiagram({
    super.key,
    required this.muscleGroup,
    required this.forceVector,
    this.compactSilhouetteOnly = false,
  });

  @override
  State<BiomechanicsDiagram> createState() => _BiomechanicsDiagramState();
}

class _BiomechanicsDiagramState extends State<BiomechanicsDiagram> {
  static Map<String, List<Path>>? _cachedPaths;

  @override
  void initState() {
    super.initState();
    _loadPaths();
  }

  Future<void> _loadPaths() async {
    if (_cachedPaths != null) return;
    try {
      final raw = await rootBundle.loadString('assets/data/muscle_map_male_front.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final Map<String, List<Path>> parsed = {};
      for (final entry in decoded.entries) {
        final list = (entry.value as List<dynamic>).cast<String>();
        parsed[entry.key] = list.map((s) => parseSvgPathData(s)).toList();
      }
      _cachedPaths = parsed;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compactSilhouetteOnly) {
      return SizedBox(
        width: 90,
        height: 190,
        child: _cachedPaths == null
            ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
            : RepaintBoundary(
                child: CustomPaint(
                  painter: _AnatomicalMusclePainter(
                    musclePaths: _cachedPaths!,
                    targetMuscle: widget.muscleGroup.toLowerCase(),
                  ),
                ),
              ),
      );
    }

    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.darkBackground.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _cachedPaths == null
                ? null
                : () {
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: AppTheme.darkSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: SizedBox(
                            width: 280,
                            height: 420,
                            child: CustomPaint(
                              painter: _AnatomicalMusclePainter(
                                musclePaths: _cachedPaths!,
                                targetMuscle: widget.muscleGroup.toLowerCase(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
            child: SizedBox(
              width: 72,
              height: 94,
              child: _cachedPaths == null
                  ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : RepaintBoundary(
                      child: CustomPaint(
                        painter: _AnatomicalMusclePainter(
                          musclePaths: _cachedPaths!,
                          targetMuscle: widget.muscleGroup.toLowerCase(),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Target: ${widget.muscleGroup}',
                  style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'Force Vector: ${widget.forceVector}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[300], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnatomicalMusclePainter extends CustomPainter {
  final Map<String, List<Path>> musclePaths;
  final String targetMuscle;

  _AnatomicalMusclePainter({required this.musclePaths, required this.targetMuscle});

  bool _isHighlighted(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('chest')) return s == 'chest';
    if (targetMuscle.contains('lower legs') || targetMuscle.contains('calf') || targetMuscle.contains('calves')) return s == 'calves';
    if (targetMuscle.contains('upper legs') || targetMuscle.contains('quad') || targetMuscle.contains('leg')) return s == 'quadriceps';
    if (targetMuscle.contains('upper arms') || targetMuscle.contains('bicep')) return s == 'biceps';
    if (targetMuscle.contains('lower arms') || targetMuscle.contains('forearm')) return s == 'forearm';
    if (targetMuscle.contains('shoulder') || targetMuscle.contains('delt')) return s == 'deltoids';
    if (targetMuscle.contains('waist') || targetMuscle.contains('ab')) return s == 'abs' || s == 'obliques';
    if (targetMuscle.contains('back')) return s == 'trapezius' || s == 'deltoids' || s == 'obliques';
    if (targetMuscle.contains('neck')) return s == 'trapezius';
    if (targetMuscle.contains('cardio')) return s == 'quadriceps' || s == 'calves' || s == 'abs';
    return s == targetMuscle;
  }

  bool _isSynergist(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('chest')) return s == 'deltoids' || s == 'biceps';
    if (targetMuscle.contains('back')) return s == 'biceps' || s == 'forearm';
    if (targetMuscle.contains('upper legs')) return s == 'calves' || s == 'abs';
    if (targetMuscle.contains('upper arms')) return s == 'forearm' || s == 'deltoids';
    if (targetMuscle.contains('shoulder')) return s == 'trapezius' || s == 'chest';
    if (targetMuscle.contains('waist')) return s == 'quadriceps';
    return false;
  }

  bool _isStabilizer(String slug) {
    final s = slug.toLowerCase();
    if (targetMuscle.contains('upper arms')) return s == 'abs' || s == 'quadriceps' || s == 'trapezius';
    if (targetMuscle.contains('chest')) return s == 'abs' || s == 'forearm';
    if (targetMuscle.contains('back')) return s == 'abs' || s == 'quadriceps';
    if (targetMuscle.contains('upper legs')) return s == 'obliques' || s == 'trapezius';
    if (targetMuscle.contains('shoulder')) return s == 'abs' || s == 'quadriceps';
    return s == 'abs';
  }

  @override
  void paint(Canvas canvas, Size size) {
    // MuscleMap coordinate space is roughly 0..724 x 0..1448
    final scale = size.height / 1448.0;
    canvas.save();
    canvas.translate((size.width - 724 * scale) / 2, 0);
    canvas.scale(scale, scale);

    final basePaint = Paint()
      ..color = const Color(0xFF262A34)
      ..style = PaintingStyle.fill;

    final baseStrokePaint = Paint()
      ..color = const Color(0xFF3E4554)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final hotGlowPaint = Paint()
      ..color = AppTheme.primaryColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final hotPaint = Paint()
      ..color = AppTheme.primaryColor //  -      deg    deg
      ..style = PaintingStyle.fill;

    final synergistPaint = Paint()
      ..color = const Color(0xFF8B5CF6) //   deg     
      ..style = PaintingStyle.fill;

    final riskPaint = Paint()
      ..color = const Color(0xFFFF3B30) //   deg -  deg        deg
      ..style = PaintingStyle.fill;

    for (final entry in musclePaths.entries) {
      final isHot = _isHighlighted(entry.key);
      final isSynergist = !isHot && _isSynergist(entry.key);
      final isRisk = !isHot && !isSynergist && _isStabilizer(entry.key);
      final paint = isHot
          ? hotPaint
          : (isSynergist ? synergistPaint : (isRisk ? riskPaint : basePaint));
      for (final path in entry.value) {
        if (isHot) canvas.drawPath(path, hotGlowPaint);
        canvas.drawPath(path, paint);
        if (!isHot && !isSynergist && !isRisk) {
          canvas.drawPath(path, baseStrokePaint);
        }
      }
    }
    canvas.restore();

    //   deg    deg       deg
    final arrowPaint = Paint()
      ..color = const Color(0xFFA78BFA)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final ax = size.width - 10;
    if (targetMuscle.contains('back') || targetMuscle.contains('pull')) {
      canvas.drawLine(Offset(ax, 18), Offset(ax, 52), arrowPaint);
      canvas.drawLine(Offset(ax, 52), Offset(ax - 5, 45), arrowPaint);
      canvas.drawLine(Offset(ax, 52), Offset(ax + 5, 45), arrowPaint);
    } else {
      canvas.drawLine(Offset(ax, 52), Offset(ax, 18), arrowPaint);
      canvas.drawLine(Offset(ax, 18), Offset(ax - 5, 25), arrowPaint);
      canvas.drawLine(Offset(ax, 18), Offset(ax + 5, 25), arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnatomicalMusclePainter oldDelegate) => oldDelegate.targetMuscle != targetMuscle;
}

