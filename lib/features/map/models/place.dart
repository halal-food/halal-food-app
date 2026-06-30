class Place {
  final String id;
  final String name;
  final String category;
  final double latitude;
  final double longitude;
  final double rating;
  final bool verified;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.verified,
  });
}