import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'local_exercise_datasource.dart';

class JsonExerciseLoader {
  static Future<List<ExerciseItem>> loadFromAssets() async {
    try {
      final rawJson = await rootBundle.loadString('assets/data/exercises_gif_compact.json');
      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;

      return decoded.map((item) {
        final map = item as Map<String, dynamic>;
        final equipmentStr = map['equipment'] as String? ?? 'body weight';
        final bodyPart = map['body_part'] as String? ?? 'general';
        final gifUrl = map['gif'] as String? ?? '';
        final instruction = map['instruction'] as String? ?? 'Perform with controlled tempo.';

        final isHome = equipmentStr == 'body weight' ||
            equipmentStr == 'dumbbell' ||
            equipmentStr == 'band' ||
            equipmentStr == 'kettlebell';

        return ExerciseItem(
          id: map['id'] as String? ?? 'ex',
          name: map['name'] as String? ?? 'Exercise',
          muscleGroup: bodyPart,
          synergists: const [],
          location: isHome ? 'both' : 'gym',
          equipment: [equipmentStr],
          forceVector: 'Targeted $bodyPart movement',
          commonMistakes: const ['Control the eccentric phase and avoid momentum'],
          alternativeIds: const [],
          geekNote: instruction,
          imageUrls: gifUrl.isNotEmpty ? [gifUrl] : const [],
        );
      }).toList();
    } catch (_) {
      return LocalExerciseDataSource.exercises;
    }
  }
}
