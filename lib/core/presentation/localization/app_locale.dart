import 'package:flutter/material.dart';

/// Глобальный контроллер языка приложения ('ru' | 'en')
class AppLocale {
  static final ValueNotifier<String> current = ValueNotifier<String>('en');

  static bool get isRu => current.value == 'ru';

  static void setLanguage(String lang) {
    if (lang == 'ru' || lang == 'en') {
      current.value = lang;
    }
  }
}

class AppStrings {
  static const Map<String, Map<String, String>> _dict = {
    'en': {
      'nav_home': 'Home',
      'nav_workouts': 'Workouts',
      'nav_nutrition': 'Nutrition',
      'nav_progress': 'Progress',
      'nav_knowledge': 'Knowledge',
      'start_workout': "Start Today's Workout",
      'goal_muscle': 'Muscle',
      'goal_fatloss': 'Fat Loss',
      'goal_recomp': 'Cut / Recomp',
      'goal_balance': 'Balance',
    },
    'ru': {
      'nav_home': 'Главная',
      'nav_workouts': 'Тренировки',
      'nav_nutrition': 'Питание',
      'nav_progress': 'Прогресс',
      'nav_knowledge': 'Знания',
      'start_workout': 'Начать тренировку',
      'goal_muscle': 'Набор массы',
      'goal_fatloss': 'Похудение',
      'goal_recomp': 'Просушка',
      'goal_balance': 'Баланс',
    },
  };

  static String t(String key) {
    final lang = AppLocale.current.value;
    return _dict[lang]?[key] ?? _dict['en']?[key] ?? key;
  }
}
