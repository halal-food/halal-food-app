import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Хранит последний успешный ответ сервера, чтобы приложение
/// работало без сети.
class PlacesCache {
  static const String _key = 'places_cache_json';

  Future<String?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_key);
    } catch (e) {
      debugPrint('Places cache load error: $e');
      return null;
    }
  }

  Future<void> save(String json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, json);
    } catch (e) {
      debugPrint('Places cache save error: $e');
    }
  }
}