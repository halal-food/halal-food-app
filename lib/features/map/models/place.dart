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
}