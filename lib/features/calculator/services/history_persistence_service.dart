import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/calculator_theme.dart';
import '../models/calculation_record.dart';

class HistoryPersistenceService {
  static const String _keyHistory = 'calculator_history_records_v1';
  static const String _keyTheme = 'calculator_saved_theme_v1';
  static const String _keyIsRadian = 'calculator_is_radian_v1';
  static const String _keyIsScientific = 'calculator_is_scientific_v1';

  final SharedPreferences? _prefs;

  HistoryPersistenceService([this._prefs]);

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  Future<List<CalculationRecord>> loadHistory() async {
    try {
      final prefs = await _getPrefs();
      final jsonStr = prefs.getString(_keyHistory);
      if (jsonStr == null || jsonStr.trim().isEmpty) {
        return [];
      }

      final dynamic decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded
            .map((item) => CalculationRecord.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<CalculationRecord> history) async {
    try {
      final prefs = await _getPrefs();
      final listMaps = history.map((e) => e.toJson()).toList();
      final jsonStr = jsonEncode(listMaps);
      await prefs.setString(_keyHistory, jsonStr);
    } catch (_) {
      // Silently ignore or handle write issues gracefully
    }
  }

  Future<void> clearHistory() async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(_keyHistory);
    } catch (_) {}
  }

  Future<CalculatorThemeType?> loadTheme() async {
    try {
      final prefs = await _getPrefs();
      final name = prefs.getString(_keyTheme);
      return parseLegacyOrIdentityType(name);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTheme(CalculatorThemeType type) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setString(_keyTheme, type.name);
    } catch (_) {}
  }

  Future<bool?> loadIsRadian() async {
    try {
      final prefs = await _getPrefs();
      return prefs.getBool(_keyIsRadian);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveIsRadian(bool isRadian) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setBool(_keyIsRadian, isRadian);
    } catch (_) {}
  }

  Future<bool?> loadIsScientific() async {
    try {
      final prefs = await _getPrefs();
      return prefs.getBool(_keyIsScientific);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveIsScientific(bool isScientific) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setBool(_keyIsScientific, isScientific);
    } catch (_) {}
  }
}
