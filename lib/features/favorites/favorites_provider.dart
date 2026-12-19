import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Хранит id избранных мест и сохраняет их на телефоне.
class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'favorite_place_ids';

  // Set сохраняет порядок добавления: новые места в конце списка.
  final Set<String> _ids = <String>{};

  SharedPreferences? _prefs;

  /// Избранные id в порядке добавления.
  List<String> get ids => List.unmodifiable(_ids);

  bool get isEmpty => _ids.isEmpty;

  bool isFavorite(String id) => _ids.contains(id);

  /// Читает сохранённые id. Вызывается один раз при старте приложения.
  Future<void> load() async {
    try {
      final prefs = _prefs = await SharedPreferences.getInstance();
      _ids
        ..clear()
        ..addAll(prefs.getStringList(_storageKey) ?? const <String>[]);
      notifyListeners();
    } catch (e) {
      debugPrint('Favorites load error: $e');
    }
  }

  /// Добавляет место в избранное или убирает его оттуда.
  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) {
      _ids.add(id);
    }
    notifyListeners();
    await _save();
  }

  /// Полностью очищает избранное.
  Future<void> clear() async {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = _prefs ??= await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, _ids.toList());
    } catch (e) {
      debugPrint('Favorites save error: $e');
    }
  }
}