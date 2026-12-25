import 'dart:async';
import 'package:flutter/material.dart';

/// Анимированный превью-виджет упражнения (циклично переключает старт/финиш кадры как GIF)
class AnimatedExercisePreview extends StatefulWidget {
  final List<String> imageUrls;

  const AnimatedExercisePreview({super.key, required this.imageUrls});

  @override
  State<AnimatedExercisePreview> createState() => _AnimatedExercisePreviewState();
}

class _AnimatedExercisePreviewState extends State<AnimatedExercisePreview> {
  int _frameIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.imageUrls.length > 1) {
      _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
        if (mounted) {
          setState(() => _frameIndex = (_frameIndex + 1) % widget.imageUrls.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => Dialog(
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Image.network(
                widget.imageUrls[_frameIndex],
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Image.network(
            widget.imageUrls[_frameIndex],
            key: ValueKey(widget.imageUrls[_frameIndex]),
            width: 110,
            height: 110,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
