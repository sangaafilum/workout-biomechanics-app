import 'package:flutter/material.dart';
import '../../../core/presentation/theme/app_theme.dart';

class WorkoutCalendarStrip extends StatelessWidget {
  final int selectedDayIndex;
  final int weekNumber;
  final ValueChanged<int> onDaySelected;
  final VoidCallback onPrevWeek;
  final VoidCallback onNextWeek;

  const WorkoutCalendarStrip({
    super.key,
    required this.selectedDayIndex,
    required this.weekNumber,
    required this.onDaySelected,
    required this.onPrevWeek,
    required this.onNextWeek,
  });

  @override
  Widget build(BuildContext context) {
    const trainingDays = ['Mon', 'Wed', 'Fri', 'Sat'];
    const trainingDayIndices = [0, 2, 4, 5];
    final todayIdx = DateTime.now().weekday - 1;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: weekNumber > 1 ? onPrevWeek : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              'Block ${(weekNumber - 1) ~/ 8 + 1} • Week $weekNumber / 104',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            IconButton(
              onPressed: weekNumber < 104 ? onNextWeek : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: trainingDays.length,
            itemBuilder: (context, idx) {
              final realDayIdx = trainingDayIndices[idx];
              final isSelected = selectedDayIndex == realDayIdx;
              final isDone = realDayIdx < todayIdx;

              return GestureDetector(
                onTap: () => onDaySelected(realDayIdx),
                child: Container(
                  width: 68,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor.withValues(alpha: 0.15)
                        : const Color(0xFF161922),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : const Color(0xFF252A37),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        trainingDays[idx],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? AppTheme.primaryColor : Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone ? AppTheme.primaryColor : const Color(0xFF29B6F6),
                        ),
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
