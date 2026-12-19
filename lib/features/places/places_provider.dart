import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../map/data/places_repository.dart';
import '../map/models/place.dart';
import 'places_api.dart';
import 'places_cache.dart';

enum PlacesStatus { loading, ready, error }

/// Единый источник списка мест для всего приложения.
/// Сервер → кэш (если нет сети) → демо-данные (если сервер не задан).
class PlacesProvider extends ChangeNotifier {
  PlacesProvider({PlacesApi? api, PlacesCache? cache})
      : _api = api ?? PlacesApi(),
        _cache = cache ?? PlacesCache() {
    _watchConnectivity();
  }

  final PlacesApi _api;
  final PlacesCache _cache;

  List<Place> _places = const [];
  PlacesStatus _status = PlacesStatus.loading;
  bool _offline = false;
  String _errorMessage = '';

  Future<void>? _inFlight;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  List<Place> get places => _places;
  PlacesStatus get status => _status;
  bool get isLoading => _status == PlacesStatus.loading;
  bool get hasError => _status == PlacesStatus.error;

  /// Показаны сохранённые данные, потому что сервер недоступен.
  bool get isOffline => _offline;

  String get errorMessage => _errorMessage;

  Place? getById(String id) {
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  /// Загружает места. Повторный вызов во время загрузки вернёт ту же загрузку.
  Future<void> load() {
    return _inFlight ??= _load().whenComplete(() => _inFlight = null);
  }

  /// Для pull-to-refresh и кнопки «Повторить».
  Future<void> refresh() => load();

  Future<void> _load() async {
    // Сервер не задан: демо-данные.
    if (!AppConfig.hasServer) {
      _places = const PlacesRepository().getAllPlaces();
      _status = PlacesStatus.ready;
      _offline = false;
      notifyListeners();
      return;
    }

    if (_places.isEmpty) {
      _status = PlacesStatus.loading;
      notifyListeners();
    }

    try {
      final raw = await _api.fetchRaw(AppConfig.placesUrl);
      final places = Place.listFromJson(jsonDecode(raw));

      _places = places;
      _status = PlacesStatus.ready;
      _offline = false;
      _errorMessage = '';
      notifyListeners();

      // Кэшируем только то, что удалось разобрать.
      await _cache.save(raw);
    } catch (e) {
      debugPrint('Places load error: $e');
      _errorMessage = e is PlacesApiException
          ? e.message
          : 'Не удалось загрузить данные';

      // Нет свежих данных: берём то, что уже есть, или кэш.
      if (_places.isEmpty) {
        await _restoreFromCache();
      }

      if (_places.isNotEmpty) {
        _status = PlacesStatus.ready;
        _offline = true;
      } else {
        _status = PlacesStatus.error;
      }
      notifyListeners();
    }
  }

  Future<void> _restoreFromCache() async {
    final cached = await _cache.load();
    if (cached == null) return;

    try {
      _places = Place.listFromJson(jsonDecode(cached));
    } catch (e) {
      debugPrint('Places cache parse error: $e');
    }
  }

  // Когда интернет вернулся, а данные не свежие, обновляем сами.
  void _watchConnectivity() {
    try {
      _connectivitySub =
          Connectivity().onConnectivityChanged.listen((results) {
            final online = results.any((r) => r != ConnectivityResult.none);
            if (online && AppConfig.hasServer && (hasError || _offline)) {
              load();
            }
          });
    } catch (e) {
      debugPrint('Connectivity watch error: $e');
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}