import 'package:flutter/foundation.dart';

import 'place_category.dart';

class Place {
  final String id;

  final String name;

  final PlaceCategory category;

  final String address;

  final String phone;

  final double latitude;
  final double longitude;

  final double rating;

  final int reviews;

  final bool verified;

  final bool isOpen;

  /// Путь к картинке в assets (assets/...) или ссылка (https://...).
  final String image;

  final List<String> services;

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
  });

  /// Создаёт место из JSON. Обязательны: id, name, category, latitude, longitude.
  /// category: restaurant | cafe | market | mosque.
  factory Place.fromJson(Map<String, dynamic> json) {
    final category = PlaceCategory.values.asNameMap()[json['category']];
    if (category == null) {
      throw FormatException('Unknown category: ${json['category']}');
    }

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
      services: (json['services'] as List?)
          ?.map((service) => service.toString())
          .toList() ??
          const <String>[],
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