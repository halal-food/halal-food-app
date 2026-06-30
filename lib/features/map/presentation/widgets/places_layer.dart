import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../data/places_repository.dart';
import '../../models/place.dart';
import 'place_marker.dart';

class PlacesLayer extends StatelessWidget {
  final void Function(Place place) onPlaceTap;

  const PlacesLayer({
    super.key,
    required this.onPlaceTap,
  });

  @override
  Widget build(BuildContext context) {
    const repository = PlacesRepository();

    final places = repository.getAllPlaces();

    return MarkerLayer(
      markers: places.map((place) {
        return buildPlaceMarker(
          context,
          place,
              () => onPlaceTap(place),
        );
      }).toList(),
    );
  }
}