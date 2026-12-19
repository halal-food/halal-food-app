/// Настройки приложения. Адрес сервера задаётся при запуске:
///   flutter run --dart-define=PLACES_URL=https://example.com/places.json
/// Если адрес не задан, приложение работает на демо-данных.
class AppConfig {
  AppConfig._();

  static const String placesUrl = String.fromEnvironment('PLACES_URL');

  static bool get hasServer => placesUrl.isNotEmpty;
}