import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../services/location_service.dart';

/// Единый источник позиции пользователя для всего приложения.
/// Карта и главный экран берут позицию отсюда, поэтому GPS и запрос
/// разрешений не выполняются одновременно в двух местах.
class UserLocationProvider extends ChangeNotifier {
  final LocationService _service = LocationService();

  LatLng? _position;
  Future<LatLng?>? _inFlight;

  /// Последняя известная позиция или null, если она ещё не получена.
  LatLng? get position => _position;

  /// Определяет позицию. Если запрос уже идёт, возвращает его же.
  /// При неудаче возвращает null (старая позиция при этом сохраняется).
  Future<LatLng?> refresh() {
    return _inFlight ??= _load().whenComplete(() => _inFlight = null);
  }

  Future<LatLng?> _load() async {
    try {
      final result = await _service.getCurrentLocation();
      if (result == null) return null;

      final point = LatLng(result.latitude, result.longitude);
      _position = point;
      notifyListeners();
      return point;
    } catch (e) {
      debugPrint('UserLocationProvider error: $e');
      return null;
    }
  }

  /// Расстояние до точки в метрах или null, если позиция неизвестна.
  double? distanceTo(double latitude, double longitude) {
    final point = _position;
    if (point == null) return null;

    return Geolocator.distanceBetween(
      point.latitude,
      point.longitude,
      latitude,
      longitude,
    );
  }
}