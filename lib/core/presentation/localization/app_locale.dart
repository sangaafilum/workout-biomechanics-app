import 'package:flutter/material.dart';

///         ('ru' | 'en')
class AppLocale {
  static final ValueNotifier<String> current = ValueNotifier<String>('ru');

  static bool get isRu => current.value == 'ru';

  static void setLanguage(String lang) {
    if (lang == 'ru' || lang == 'en') {
      current.value = lang;
    }
  }
}
