import 'package:dio/dio.dart';

/// Ошибка загрузки с сообщением, понятным пользователю.
class PlacesApiException implements Exception {
  final String message;

  const PlacesApiException(this.message);

  @override
  String toString() => message;
}

class PlacesApi {
  PlacesApi({Dio? dio})
      : _dio = dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          // Берём ответ как текст: так его можно и разобрать, и закэшировать.
          responseType: ResponseType.plain,
          headers: const {'Accept': 'application/json'},
        ),
      );

  final Dio _dio;

  /// Возвращает тело ответа (JSON-текст).
  Future<String> fetchRaw(String url) async {
    try {
      final response = await _dio.get<String>(url);
      final body = response.data;

      if (body == null || body.trim().isEmpty) {
        throw const PlacesApiException('Сервер вернул пустой ответ');
      }
      return body;
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw const PlacesApiException('Сервер не отвечает. Попробуйте позже');
        case DioExceptionType.connectionError:
          throw const PlacesApiException('Нет подключения к интернету');
        case DioExceptionType.badResponse:
          final code = e.response?.statusCode;
          throw PlacesApiException('Сервер вернул ошибку ($code)');
        default:
          throw const PlacesApiException('Не удалось загрузить данные');
      }
    }
  }
}