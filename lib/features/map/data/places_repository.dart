import '../models/place.dart';
import 'demo_places.dart';

class PlacesRepository {
  const PlacesRepository();

  List<Place> getAllPlaces() {
    return demoPlaces;
  }

  Place? getById(String id) {
    try {
      return demoPlaces.firstWhere(
            (place) => place.id == id,
      );
    } catch (_) {
      return null;
    }
  }
}