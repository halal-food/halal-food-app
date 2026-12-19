import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class LauncherService {
  /// Открывает построение маршрута до точки.
  /// Сначала пробует приложение карт (geo:), затем браузер с Google Maps.
  Future<bool> openRoute({
    required double latitude,
    required double longitude,
    required String name,
  }) async {
    final geoUri = Uri.parse(
      'geo:$latitude,$longitude?q=$latitude,$longitude(${Uri.encodeComponent(name)})',
    );

    final webUri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$latitude,$longitude',
    });

    return await _launch(geoUri) || await _launch(webUri);
  }

  /// Открывает сайт в браузере. Если схема не указана, добавляет https.
  Future<bool> openWebsite(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return Future.value(false);

    final withScheme =
    trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : 'https://$trimmed';

    final uri = Uri.tryParse(withScheme);
    if (uri == null) return Future.value(false);

    return _launch(uri);
  }

  /// Открывает номеронабиратель с готовым номером (звонок не начинается сам).
  Future<bool> call(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return Future.value(false);

    return _launch(Uri(scheme: 'tel', path: cleaned));
  }

  Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Launch error for $uri: $e');
      return false;
    }
  }
}