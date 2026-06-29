class Place {
  final String id;
  final String name;
  final String category;
  final String city;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final bool verified;
  final bool openNow;
  final double distanceKm;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.verified,
    required this.openNow,
    required this.distanceKm,
  });
}