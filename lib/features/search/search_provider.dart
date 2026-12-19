import 'package:flutter/foundation.dart';

import '../map/models/place.dart';
import '../map/models/place_category.dart';
import '../map/models/place_details.dart';

/// Состояние поиска: запрос и фильтры. Общее для главной и вкладки «Поиск».
class SearchProvider extends ChangeNotifier {
  String _query = '';
  PlaceCategory? _category;
  bool _onlyOpen = false;
  bool _onlyVerified = false;

  String get query => _query;
  PlaceCategory? get category => _category;
  bool get onlyOpen => _onlyOpen;
  bool get onlyVerified => _onlyVerified;

  bool get hasFilters =>
      _query.trim().isNotEmpty ||
          _category != null ||
          _onlyOpen ||
          _onlyVerified;

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(PlaceCategory? value) {
    if (value == _category) return;
    _category = value;
    notifyListeners();
  }

  void toggleOnlyOpen() {
    _onlyOpen = !_onlyOpen;
    notifyListeners();
  }

  void toggleOnlyVerified() {
    _onlyVerified = !_onlyVerified;
    notifyListeners();
  }

  /// Сбрасывает запрос и все фильтры.
  void reset() {
    _query = '';
    _category = null;
    _onlyOpen = false;
    _onlyVerified = false;
    notifyListeners();
  }

  /// Открывает поиск с одной выбранной категорией (с главной).
  void openWithCategory(PlaceCategory category) {
    _query = '';
    _onlyOpen = false;
    _onlyVerified = false;
    _category = category;
    notifyListeners();
  }

  /// Применяет запрос и фильтры к списку мест.
  List<Place> apply(Iterable<Place> places) {
    final needle = _query.trim().toLowerCase();

    return places.where((place) {
      if (_category != null && place.category != _category) return false;
      if (_onlyOpen && !place.isOpen) return false;
      if (_onlyVerified && place.trustLevel == HalalTrust.unverified) {
        return false;
      }
      if (needle.isEmpty) return true;

      final haystack = [
        place.name,
        place.address,
        place.category.label,
        ...place.services,
      ].join(' ').toLowerCase();

      return haystack.contains(needle);
    }).toList();
  }
}