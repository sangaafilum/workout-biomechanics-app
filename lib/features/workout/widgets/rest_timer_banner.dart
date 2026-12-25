import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/presentation/theme/app_theme.dart';

class RestTimerBanner extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final VoidCallback onAdd15;
  final VoidCallback onSub15;
  final VoidCallback onSkip;

  const RestTimerBanner({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.onAdd15,
    required this.onSub15,
    required this.onSkip,
  });

  String _format(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? (remainingSeconds / totalSeconds).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA78BFA), width: 1.5),
        boxShadow: [
          BoxShadow(color: const Color(0xFFA78BFA).withValues(alpha: 0.2), blurRadius: 12),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  backgroundColor: Colors.grey[800],
                  color: const Color(0xFFA78BFA),
                ),
                Text(
                  _format(remainingSeconds),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Smart Rest Timer', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFA78BFA))),
                Text('Take 2 3 sips of water (~100 ml)', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              onSub15();
            },
            icon: const Text('-15s', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              onAdd15();
            },
            icon: const Text('+15s', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: onSkip,
            child: const Text('Skip', style: TextStyle(color: AppTheme.primaryColor)),
          ),
        ],
      ),
    );
  }
}

