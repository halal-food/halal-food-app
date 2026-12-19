import 'package:flutter/foundation.dart';

import 'place_category.dart';
import 'place_details.dart';

class Place {
  final String id;

  final String name;

  final PlaceCategory category;

  final String address;

  final String phone;

  final double latitude;
  final double longitude;

  final double rating;

  /// Общее число отзывов.
  final int reviews;

  /// Заведение проверено командой приложения.
  final bool verified;

  final bool isOpen;

  /// Главная картинка (обложка): путь в assets (assets/...) или ссылка (https://...).
  final String image;

  final List<String> services;

  // ---- Расширенная информация (всё необязательно) ----

  /// Галерея фото. Если пусто, показывается только [image].
  final List<String> images;

  final String description;

  /// Часы работы одной строкой, например «Пн–Вс 10:00–23:00».
  final String workingHours;

  final String website;

  /// Кто проверил заведение, например «Команда Halal Food».
  final String verifiedBy;

  final DateTime? verifiedAt;

  final HalalCertificate? certificate;

  /// Что именно подтверждено: «Мясо от сертифицированного поставщика» и т.д.
  final List<String> halalFacts;

  /// Последние отзывы (не обязательно все).
  final List<PlaceReview> reviewItems;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviews,
    required this.verified,
    required this.isOpen,
    required this.image,
    required this.services,
    this.images = const [],
    this.description = '',
    this.workingHours = '',
    this.website = '',
    this.verifiedBy = '',
    this.verifiedAt,
    this.certificate,
    this.halalFacts = const [],
    this.reviewItems = const [],
  });

  /// Все фото для галереи: [images] или, если их нет, только [image].
  List<String> get gallery {
    if (images.isNotEmpty) return images;
    if (image.isNotEmpty) return [image];
    return const [];
  }

  /// Есть сертификат, срок которого не истёк.
  bool get hasValidCertificate {
    final cert = certificate;
    return cert != null && !cert.isExpired;
  }

  HalalTrust get trustLevel {
    if (hasValidCertificate) return HalalTrust.certified;
    if (verified) return HalalTrust.teamVerified;
    return HalalTrust.unverified;
  }

  /// Создаёт место из JSON. Обязательны: id, name, category, latitude, longitude.
  /// category: restaurant | cafe | market | mosque.
  factory Place.fromJson(Map<String, dynamic> json) {
    final category = PlaceCategory.values.asNameMap()[json['category']];
    if (category == null) {
      throw FormatException('Unknown category: ${json['category']}');
    }

    List<String> stringList(Object? value) =>
        (value as List?)?.map((e) => e.toString()).toList() ??
            const <String>[];

    final certJson = json['certificate'];
    final reviewsJson = json['reviewItems'];

    return Place(
      id: json['id'].toString(),
      name: json['name'] as String,
      category: category,
      address: (json['address'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      verified: (json['verified'] as bool?) ?? false,
      isOpen: (json['isOpen'] as bool?) ?? false,
      image: (json['image'] as String?) ?? '',
      services: stringList(json['services']),
      images: stringList(json['images']),
      description: (json['description'] as String?) ?? '',
      workingHours: (json['workingHours'] as String?) ?? '',
      website: (json['website'] as String?) ?? '',
      verifiedBy: (json['verifiedBy'] as String?) ?? '',
      verifiedAt: DateTime.tryParse((json['verifiedAt'] as String?) ?? ''),
      certificate: certJson is Map
          ? HalalCertificate.fromJson(certJson.cast<String, dynamic>())
          : null,
      halalFacts: stringList(json['halalFacts']),
      reviewItems: reviewsJson is List
          ? reviewsJson
          .whereType<Map>()
          .map((r) => PlaceReview.fromJson(r.cast<String, dynamic>()))
          .toList()
          : const [],
    );
  }

  /// Разбирает ответ сервера: либо список мест, либо {"places": [...]}.
  /// Некорректные записи пропускаются, но если не осталось ни одной
  /// подходящей, а список был непустым, это считается ошибкой формата.
  static List<Place> listFromJson(Object? decoded) {
    final list = decoded is Map ? decoded['places'] : decoded;

    if (list is! List) {
      throw const FormatException('Expected a list of places');
    }

    final places = <Place>[];
    for (final item in list) {
      try {
        places.add(Place.fromJson((item as Map).cast<String, dynamic>()));
      } catch (e) {
        debugPrint('Skipped invalid place: $e');
      }
    }

    if (list.isNotEmpty && places.isEmpty) {
      throw const FormatException('No valid places in response');
    }

    return places;
  }
}