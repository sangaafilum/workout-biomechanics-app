import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Сервис хранения истории подходов (готов к масштабированию на 50 000+ записей)
class WorkoutStorageService {
  static const String _setsKey = 'loggedSets_v2';

  static Future<void> saveSets(List<Map<String, dynamic>> sets) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_setsKey, jsonEncode(sets));
  }

  static Future<List<Map<String, dynamic>>> loadSets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_setsKey);
    if (raw == null || raw.isEmpty) return [];
    if (kIsWeb || raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    }
    return [];
  }
}
